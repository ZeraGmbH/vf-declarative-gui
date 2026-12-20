#include "test_webglclientipc.h"
#include "webglclientipc.h"
#include "webglipcwebglclient.h"
#include "webglipcscreenserver.h"
#include <QFile>
#include <QLocalSocket>
#include <QSignalSpy>
#include <QTemporaryDir>
#include <QTest>
#include <QTimer>

QTEST_MAIN(test_webglclientipc)

void test_webglclientipc::clientInfoIsTransferred()
{
    QTemporaryDir dir;
    QVERIFY(dir.isValid());
    const QString socketName = dir.filePath(QStringLiteral("webgl-clients.sock"));

    // The screen app hosts the socket server, the webgl app connects to it
    WebGlIpcScreenServer receiver;
    WebGlIpcWebGLClient sender;

    QVERIFY(receiver.startServer(socketName));

    sender.connectToServer(socketName);
    QTRY_VERIFY(sender.isConnected());
    QTRY_VERIFY(receiver.hasConnections());

    sender.updateClients(QStringList() << QStringLiteral("192.168.1.5") << QStringLiteral("10.0.0.7"));

    QTRY_COMPARE(receiver.clientCount(), 2);
    QCOMPARE(receiver.clientAddresses(), QStringList() << QStringLiteral("192.168.1.5") << QStringLiteral("10.0.0.7"));
}

void test_webglclientipc::senderReconnectsWhenServerStartsLater()
{
    QTemporaryDir dir;
    QVERIFY(dir.isValid());
    const QString socketName = dir.filePath(QStringLiteral("webgl-clients.sock"));

    WebGlIpcScreenServer receiver;
    WebGlIpcWebGLClient sender;

    // The webgl app tries to connect before the screen app's server is up
    sender.connectToServer(socketName);
    QVERIFY(!sender.isConnected());

    QTimer::singleShot(500, [&]() {
        receiver.startServer(socketName);
    });

    QTRY_VERIFY_WITH_TIMEOUT(sender.isConnected(), 10000);
}

void test_webglclientipc::receiverResetsStateWhenSenderDisconnects()
{
    QTemporaryDir dir;
    QVERIFY(dir.isValid());
    const QString socketName = dir.filePath(QStringLiteral("webgl-clients.sock"));

    WebGlIpcScreenServer receiver;
    WebGlIpcWebGLClient sender;

    QVERIFY(receiver.startServer(socketName));
    sender.connectToServer(socketName);
    QTRY_VERIFY(receiver.hasConnections());

    sender.updateClients(QStringList() << QStringLiteral("10.0.0.1"));
    QTRY_COMPARE(receiver.clientCount(), 1);

    // The webgl app goes away - the screen app must not show stale clients
    sender.disconnectFromServer();
    QTRY_COMPARE(receiver.clientCount(), 0);
    QVERIFY(receiver.clientAddresses().isEmpty());
}

void test_webglclientipc::senderSendsCurrentStateOnConnect()
{
    QTemporaryDir dir;
    QVERIFY(dir.isValid());
    const QString socketName = dir.filePath(QStringLiteral("webgl-clients.sock"));

    WebGlIpcScreenServer receiver;
    QVERIFY(receiver.startServer(socketName));

    WebGlIpcWebGLClient sender;
    // State known before anybody is listening must still arrive -
    // connecting alone has to deliver a snapshot
    sender.updateClients(QStringList() << QStringLiteral("10.0.0.9"));
    sender.connectToServer(socketName);

    QTRY_VERIFY(receiver.hasConnections());
    QTRY_COMPARE(receiver.clientCount(), 1);
    QCOMPARE(receiver.clientAddresses(), QStringList() << QStringLiteral("10.0.0.9"));
}

void test_webglclientipc::receiverHandlesGarbageAndPartialLines()
{
    QTemporaryDir dir;
    QVERIFY(dir.isValid());
    const QString socketName = dir.filePath(QStringLiteral("webgl-clients.sock"));

    WebGlIpcScreenServer receiver;
    QVERIFY(receiver.startServer(socketName));

    // Act as a broken webgl app: garbage and a line split across writes
    QLocalSocket fakeClient;
    fakeClient.connectToServer(socketName);
    QVERIFY(fakeClient.waitForConnected(5000));
    QTRY_VERIFY(receiver.hasConnections());

    fakeClient.write("not json\n");
    fakeClient.write("{\"addresses\":[\"1.2.3.4\"]}");
    fakeClient.flush();
    QTest::qWait(200);
    // Garbage is ignored, the partial line is not applied yet
    QCOMPARE(receiver.clientCount(), 0);

    fakeClient.write("\n");
    fakeClient.flush();
    QTRY_COMPARE(receiver.clientCount(), 1);
}

void test_webglclientipc::serverStartsAgainAfterStaleSocketFile()
{
    QTemporaryDir dir;
    QVERIFY(dir.isValid());
    const QString socketName = dir.filePath(QStringLiteral("webgl-clients.sock"));

    {
        // A previous run left the socket file behind
        WebGlIpcScreenServer first;
        QVERIFY(first.startServer(socketName));
        QVERIFY(QFile::exists(socketName));
    }

    // The screen app restarts - listen() must succeed despite the stale file
    WebGlIpcScreenServer second;
    QVERIFY(second.startServer(socketName));
}

void test_webglclientipc::staleSenderBacksOffWhenNewerTakesOver()
{
    QTemporaryDir dir;
    QVERIFY(dir.isValid());
    const QString socketName = dir.filePath(QStringLiteral("webgl-clients.sock"));

    WebGlIpcScreenServer receiver;
    QVERIFY(receiver.startServer(socketName));
    QSignalSpy acceptedSpy(&receiver, &WebGlIpcScreenServer::webglAppConnected);
    QVERIFY(acceptedSpy.isValid());

    WebGlIpcWebGLClient first;
    first.connectToServer(socketName);
    QTRY_VERIFY(receiver.hasConnections());

    WebGlIpcWebGLClient newer;
    newer.connectToServer(socketName);
    QTRY_VERIFY_WITH_TIMEOUT(newer.isConnected(), 5000);

    // Wait longer than the sender's reconnect interval: the stale sender
    // must give up instead of fighting the newer connection
    QTest::qWait(3000);

    QCOMPARE(acceptedSpy.count(), 2);
    QVERIFY(newer.isConnected());
    QVERIFY(!first.isConnected());
    QVERIFY(receiver.hasConnections());
}

void test_webglclientipc::v4MappedAddressesAreStrippedOfTheirPrefix()
{
    // The helper: only a real IPv4 behind the prefix is stripped
    QCOMPARE(WebGLClientIpc::normalizeIpAddress(QStringLiteral("::ffff:192.168.2.126")),
             QStringLiteral("192.168.2.126"));
    QCOMPARE(WebGLClientIpc::normalizeIpAddress(QStringLiteral("::FFFF:192.168.2.126")),
             QStringLiteral("192.168.2.126"));
    QCOMPARE(WebGLClientIpc::normalizeIpAddress(QStringLiteral("::ffff:not-an-ip")),
             QStringLiteral("::ffff:not-an-ip"));
    QCOMPARE(WebGLClientIpc::normalizeIpAddress(QStringLiteral("::1")),
             QStringLiteral("::1"));
    QCOMPARE(WebGLClientIpc::normalizeIpAddress(QStringLiteral("10.0.0.7")),
             QStringLiteral("10.0.0.7"));

    // End to end: the sender must never put the prefix on the wire
    QTemporaryDir dir;
    QVERIFY(dir.isValid());
    const QString socketName = dir.filePath(QStringLiteral("webgl-clients.sock"));

    WebGlIpcScreenServer receiver;
    QVERIFY(receiver.startServer(socketName));
    WebGlIpcWebGLClient sender;
    sender.connectToServer(socketName);
    QTRY_VERIFY(receiver.hasConnections());

    sender.updateClients(QStringList()
                         << QStringLiteral("::ffff:192.168.2.126")
                         << QStringLiteral("10.0.0.7")
                         << QStringLiteral("::1"));

    QTRY_COMPARE(receiver.clientCount(), 3);
    QCOMPARE(receiver.clientAddresses(), QStringList()
             << QStringLiteral("192.168.2.126")
             << QStringLiteral("10.0.0.7")
             << QStringLiteral("::1"));
}