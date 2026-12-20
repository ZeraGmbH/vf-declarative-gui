#ifndef WEBGLIPCSCREENSERVER_H
#define WEBGLIPCSCREENSERVER_H

#include "webglclientipc.h"
#include <QByteArray>
#include <QObject>
#include <QStringList>
#include <QLocalServer>
#include <QLocalSocket>

// Runs in the screen app: hosts the IPC socket server and receives
// information about connected WebGL clients (count and IP addresses)
// from the webgl app. Deliberately QML-agnostic - the QML registration
// (if any) is done by the caller.
class WebGlIpcScreenServer : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int clientCount READ clientCount NOTIFY clientCountChanged)
    Q_PROPERTY(QStringList clientAddresses READ clientAddresses NOTIFY clientAddressesChanged)
public:
    explicit WebGlIpcScreenServer(QObject *parent = nullptr);

    bool startServer(const QString &socketName = WebGLClientIpc::socketName());

    int clientCount() const;
    QStringList clientAddresses() const;
    bool hasConnections() const;

signals:
    void clientCountChanged();
    void clientAddressesChanged();
    void webglAppConnected();

private slots:
    void acceptClient();
    void clientDisconnected();
    void readUpdates();
    void applyUpdate(const QByteArray &line);

private:
    QLocalServer *m_server = nullptr;
    QLocalSocket *m_socket = nullptr;
    QByteArray m_buffer;
    int m_clientCount = 0;
    QStringList m_addresses;
};

#endif // WEBGLIPCSCREENSERVER_H
