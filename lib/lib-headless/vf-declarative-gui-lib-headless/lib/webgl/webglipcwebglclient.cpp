#include "webglipcwebglclient.h"

#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocalSocket>

WebGlIpcWebGLClient::WebGlIpcWebGLClient(QObject *parent) : QObject(parent)
{
    m_socket = new QLocalSocket(this);
    connect(m_socket, &QLocalSocket::connected, this, &WebGlIpcWebGLClient::sendSnapshot);
    connect(m_socket, &QLocalSocket::disconnected, this, &WebGlIpcWebGLClient::scheduleReconnect);
#if QT_VERSION < QT_VERSION_CHECK(5, 15, 0)
    // Qt < 5.15 has no errorOccurred. The QLocalSocket::error signal is
    // overloaded with the error() method and hides QAbstractSocket::error,
    // so the signal has to be picked out with a cast
    connect(m_socket, static_cast<void (QLocalSocket::*)(QLocalSocket::LocalSocketError)>(&QLocalSocket::error), this, &WebGlIpcWebGLClient::scheduleReconnect);
#else
    connect(m_socket, &QLocalSocket::errorOccurred, this, &WebGlIpcWebGLClient::scheduleReconnect);
#endif

    m_retryTimer.setSingleShot(true);
    m_retryTimer.setInterval(1000);
    connect(&m_retryTimer, &QTimer::timeout, this, [this]() {
        if(!m_replaced)
            m_socket->connectToServer(m_socketName);
    });
    connect(m_socket, &QLocalSocket::readyRead, this, &WebGlIpcWebGLClient::readServerMessage);
}

void WebGlIpcWebGLClient::connectToServer(const QString &socketName)
{
    m_socketName = socketName;
    m_replaced = false;
    m_socket->connectToServer(socketName);
}

void WebGlIpcWebGLClient::disconnectFromServer()
{
    // An explicit disconnect must not trigger auto-reconnect
    m_socketName.clear();
    m_socket->disconnectFromServer();
}

bool WebGlIpcWebGLClient::isConnected() const
{
    return m_socket->state() == QLocalSocket::ConnectedState;
}

void WebGlIpcWebGLClient::sendSnapshot()
{
    qInfo("WebGlIpcWebGLClient: connected to screen app");
    // A (re)connected receiver must learn the current state right away
    updateClients(m_lastAddresses);
}

void WebGlIpcWebGLClient::scheduleReconnect()
{
    if(!m_socketName.isEmpty() && !m_replaced)
        m_retryTimer.start();
}

void WebGlIpcWebGLClient::readServerMessage()
{
    // The server may tell a stale connection to give up - a newer webgl
    // app has taken over and must not be fought with endless reconnects
    while(m_socket->canReadLine()) {
        const QByteArray line = m_socket->readLine();
        QJsonParseError parseError;
        const QJsonDocument document = QJsonDocument::fromJson(line, &parseError);
        if(parseError.error != QJsonParseError::NoError || !document.isObject())
            continue;
        if(document.object().value(QStringLiteral("go_away")).toBool()) {
            qInfo("WebGlIpcWebGLClient: replaced by a newer webgl app - giving up");
            m_replaced = true;
            m_retryTimer.stop();
        }
    }
}

void WebGlIpcWebGLClient::updateClients(const QStringList &addresses)
{
    // The addresses arrive as the websocket server sees them - strip the
    // IPv4-mapped prefix before they enter the IPC and the snapshot
    QStringList normalized;
    normalized.reserve(addresses.size());
    for(const QString &address : addresses)
        normalized.append(WebGLClientIpc::normalizeIpAddress(address));

    m_lastAddresses = normalized;
    if(!isConnected())
        return;
    QJsonObject update;
    update.insert(QStringLiteral("addresses"), QJsonArray::fromStringList(normalized));
    m_socket->write(QJsonDocument(update).toJson(QJsonDocument::Compact) + '\n');
}