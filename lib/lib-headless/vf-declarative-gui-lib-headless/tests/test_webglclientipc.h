#ifndef TEST_WEBGLCLIENTIPC_H
#define TEST_WEBGLCLIENTIPC_H

#include <QObject>

class test_webglclientipc : public QObject
{
    Q_OBJECT
private slots:
    void clientInfoIsTransferred();
    void senderReconnectsWhenServerStartsLater();
    void receiverResetsStateWhenSenderDisconnects();
    void senderSendsCurrentStateOnConnect();
    void receiverHandlesGarbageAndPartialLines();
    void serverStartsAgainAfterStaleSocketFile();
    void staleSenderBacksOffWhenNewerTakesOver();
    void v4MappedAddressesAreStrippedOfTheirPrefix();
};

#endif // TEST_WEBGLCLIENTIPC_H