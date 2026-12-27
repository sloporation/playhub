#pragma once

#include "sources/MockGameSource.h"

// Games the user defines by hand: a script, a native binary, or something run
// through Wine or Proton. Added games last until Playhub closes; saving them
// comes with the real implementation.
class CustomGameSource : public MockGameSource
{
    Q_OBJECT

public:
    explicit CustomGameSource(QObject *parent = nullptr);

    // Returns the new game's id.
    Q_INVOKABLE QString addGame(const QString &title, const QString &runner,
                                const QString &command);
};
