#ifndef WEBGLIPCWEBGLCLIENT_H
#define WEBGLIPCWEBGLCLIENT_H

#include "webglclientipc.h"

#include <QObject>
#include <QStringList>
#include <QTimer>

class QLocalSocket;

// Runs in the webgl app: sends information about connected WebGL
// clients (count and IP addresses) to the screen app, which hosts
// the IPC socket server. Reconnects on its own - the screen app is
// considered the always-on side.
class WebGlIpcWebGLClient : public QObject
{
    Q_OBJECT
public:
    explicit WebGlIpcWebGLClient(QObject *parent = nullptr);

    void connectToServer(const QString &socketName = WebGLClientIpc::socketName());
    void disconnectFromServer();
    bool isConnected() const;
    void updateClients(const QStringList &addresses);

private slots:
    void sendSnapshot();
    void scheduleReconnect();
    void readServerMessage();

private:
    QLocalSocket *m_socket = nullptr;
    QString m_socketName;
    QTimer m_retryTimer;
    QStringList m_lastAddresses;
    bool m_replaced = false;
};

#endif // WEBGLIPCWEBGLCLIENT_H
