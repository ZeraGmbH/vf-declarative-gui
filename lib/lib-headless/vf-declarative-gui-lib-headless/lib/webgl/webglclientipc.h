#ifndef WEBGLCLIENTIPC_H
#define WEBGLCLIENTIPC_H

#include <QAbstractSocket>
#include <QDir>
#include <QHostAddress>
#include <QStandardPaths>
#include <QString>

// Shared helpers for the IPC between the webgl app (WebGlIpcWebGLClient) and
// the screen app (WebGlIpcScreenServer) about connected WebGL clients.
namespace WebGLClientIpc {

// Local socket path sender and receiver use to find each other.
inline QString socketName()
{
    QString runtimeDir = QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation);
    if(runtimeDir.isEmpty())
        runtimeDir = QDir::tempPath();
    return QDir(runtimeDir).filePath(QStringLiteral("zera-webgl-clients.sock"));
}

static QString preferredIpv4ToString(const QHostAddress &peerAddress)
{
    QString ipAddressStr = peerAddress.toString();
    if (ipAddressStr == "::1")
        return "127.0.0.1";
    bool conversionOK = false;
    QHostAddress ip4Address(peerAddress.toIPv4Address(&conversionOK));
    if(conversionOK)
        ipAddressStr = ip4Address.toString();
    return ipAddressStr;
}


// The webgl app reports clients that connected over IPv4 as IPv4-mapped
// IPv6 addresses ("::ffff:192.168.2.126") because the websocket server
// listens on the wildcard address. The prefix adds no value for display,
// so strip it whenever a real IPv4 address follows it. Stripping is done
// with a plain IPv4 parse on purpose: QHostAddress keeps v4-mapped
// addresses as IPv6 and toString() keeps the prefix in Qt 5.14, 5.15 and
// 6.x alike, so the prefix has to go away explicitly.
inline QString normalizeIpAddress(const QString &address)
{
    const QString mappedPrefix = QStringLiteral("::ffff:");
    if(address.startsWith(mappedPrefix, Qt::CaseInsensitive)) {
        const QHostAddress host(address.mid(mappedPrefix.size()));
        if(host.protocol() == QAbstractSocket::IPv4Protocol)
            return host.toString();
    }
    return address;
}

} // namespace WebGLClientIpc

#endif // WEBGLCLIENTIPC_H