#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "MysticHero.generated.h"

UCLASS()
class MYSTICHUNTUE_API AMysticHero : public ACharacter
{
    GENERATED_BODY()
public:
    AMysticHero();
    virtual void Tick(float DeltaSeconds) override;
protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;
    void MoveForward(float Value);
    void MoveRight(float Value);
    void StartJump();
    void Attack();
    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Combat") float AttackDamage = 25.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Combat") float AttackRange = 180.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Combat") float AttackRadius = 65.f;
};
