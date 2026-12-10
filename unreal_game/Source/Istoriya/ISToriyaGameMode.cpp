#include "ISToriyaGameMode.h"
#include "ISToriyaCharacter.h"

AISToriyaGameMode::AISToriyaGameMode()
{
    DefaultPawnClass = AISToriyaCharacter::StaticClass();
}