#include "webglipcscreenserver.h"
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>

WebGlIpcScreenServer::WebGlIpcScreenServer(QObject *parent) : QObject(parent)
{
}

bool WebGlIpcScreenServer::startServer(const QString &socketName)
{
    m_server = new QLocalServer(this);
    // A socket file left over from a previous run would make listen() fail
    QLocalServer::removeServer(socketName);
    if(!m_server->listen(socketName)) {
        qWarning("WebGLClientReceiver: unable to listen on '%s': %s",
                 qPrintable(socketName), qPrintable(m_server->errorString()));
        m_server->deleteLater();
        m_server = nullptr;
        return false;
    }
    qInfo("WebGLClientReceiver: listening on '%s'", qPrintable(socketName));
    connect(m_server, &QLocalServer::newConnection, this, &WebGlIpcScreenServer::acceptClient);
    return true;
}

void WebGlIpcScreenServer::acceptClient()
{
    // The sockets are children of the server. Only one webgl app is
    // expected - a newer connection replaces an older one
    while(QLocalSocket *socket = m_server->nextPendingConnection()) {
        if(m_socket && m_socket != socket) {
            // Tell the stale webgl app that it has been replaced - otherwise
            // it would fight this newer connection with endless reconnects.
            // Cut its signals first - its 'disconnected' would otherwise
            // arrive late and drop the new socket
            m_socket->disconnect(this);
            QJsonObject goAway;
            goAway.insert(QStringLiteral("go_away"), true);
            m_socket->write(QJsonDocument(goAway).toJson(QJsonDocument::Compact) + '\n');
            m_socket->flush();
            m_socket->waitForBytesWritten(100);
            m_socket->close();
            m_socket->deleteLater();
        }
        m_socket = socket;
        m_buffer.clear();
        connect(socket, &QLocalSocket::readyRead, this, &WebGlIpcScreenServer::readUpdates);
        connect(socket, &QLocalSocket::disconnected, this, &WebGlIpcScreenServer::clientDisconnected);
        qInfo("WebGL client IPC: webgl app connected");
        emit webglAppConnected();
    }
}

void WebGlIpcScreenServer::clientDisconnected()
{
    m_socket = nullptr;
    m_buffer.clear();
    qInfo("WebGL client IPC: webgl app disconnected");
    // The webgl app is gone - its client information is stale
    if(!m_addresses.isEmpty()) {
        m_addresses.clear();
        emit clientAddressesChanged();
    }
    if(m_clientCount != 0) {
        m_clientCount = 0;
        emit clientCountChanged();
    }
}

int WebGlIpcScreenServer::clientCount() const
{
    return m_clientCount;
}

QStringList WebGlIpcScreenServer::clientAddresses() const
{
    return m_addresses;
}

bool WebGlIpcScreenServer::hasConnections() const
{
    return m_socket && m_socket->state() == QLocalSocket::ConnectedState;
}

void WebGlIpcScreenServer::readUpdates()
{
    // Updates are newline separated JSON - a single read may contain
    // several updates or only a part of one
    if(!m_socket)
        return;
    m_buffer += m_socket->readAll();
    int newlineIndex = -1;
    while((newlineIndex = m_buffer.indexOf('\n')) >= 0) {
        const QByteArray line = m_buffer.left(newlineIndex);
        m_buffer.remove(0, newlineIndex + 1);
        applyUpdate(line);
    }
}

void WebGlIpcScreenServer::applyUpdate(const QByteArray &line)
{
    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(line, &parseError);
    if(parseError.error != QJsonParseError::NoError || !document.isObject()) {
        qWarning("WebGLClientReceiver: ignoring malformed update: %s",
                 qPrintable(parseError.errorString()));
        return;
    }
    QStringList addresses;
    const QJsonArray jsonAddresses = document.object().value(QStringLiteral("addresses")).toArray();
    for(int i = 0; i < jsonAddresses.count(); ++i)
        addresses.append(jsonAddresses.at(i).toString());

    qInfo("WebGL clients connected: %i (%s)", addresses.count(), qPrintable(addresses.join(QStringLiteral(", "))));
    if(addresses != m_addresses) {
        m_addresses = addresses;
        emit clientAddressesChanged();
    }
    const int count = addresses.count();
    if(count != m_clientCount) {
        m_clientCount = count;
        emit clientCountChanged();
    }
}