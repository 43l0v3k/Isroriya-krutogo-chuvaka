#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "ISToriyaCharacter.generated.h"

class UCameraComponent;
class USpringArmComponent;

UCLASS()
class ISTORIYA_API AISToriyaCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    AISToriyaCharacter();

protected:
    virtual void BeginPlay() override;
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

    void MoveForward(float Value);
    void MoveRight(float Value);
    void Turn(float Value);
    void LookUp(float Value);
    void StartSprint();
    void StopSprint();

    UPROPERTY(VisibleAnywhere, Category="Camera")
    TObjectPtr<USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, Category="Camera")
    TObjectPtr<UCameraComponent> FollowCamera;

    float WalkSpeed = 360.0f;
    float SprintSpeed = 560.0f;
};