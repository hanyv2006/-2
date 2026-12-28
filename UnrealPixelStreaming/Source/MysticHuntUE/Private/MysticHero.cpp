#include "MysticHero.h"
#include "Camera/CameraComponent.h"
#include "GameFramework/SpringArmComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "EnhancedInputComponent.h"
#include "Engine/World.h"
#include "DrawDebugHelpers.h"

AMysticHero::AMysticHero()
{
    PrimaryActorTick.bCanEverTick = true;
    GetCapsuleComponent()->InitCapsuleSize(42.f, 96.f);
    GetCharacterMovement()->MaxWalkSpeed = 520.f;
    GetCharacterMovement()->JumpZVelocity = 520.f;
    GetCharacterMovement()->GravityScale = 2.2f;
    GetCharacterMovement()->bOrientRotationToMovement = true;
    bUseControllerRotationYaw = false;

    USpringArmComponent* Arm = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraArm"));
    Arm->SetupAttachment(RootComponent);
    Arm->TargetArmLength = 360.f;
    Arm->bUsePawnControlRotation = true;
    UCameraComponent* Camera = CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
    Camera->SetupAttachment(Arm);
}
void AMysticHero::Tick(float DeltaSeconds) { Super::Tick(DeltaSeconds); }
void AMysticHero::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);
    if (UEnhancedInputComponent* EIC = Cast<UEnhancedInputComponent>(PlayerInputComponent)) { }
    PlayerInputComponent->BindAxis("MoveForward", this, &AMysticHero::MoveForward);
    PlayerInputComponent->BindAxis("MoveRight", this, &AMysticHero::MoveRight);
    PlayerInputComponent->BindAction("Jump", IE_Pressed, this, &AMysticHero::StartJump);
    PlayerInputComponent->BindAction("Attack", IE_Pressed, this, &AMysticHero::Attack);
}
void AMysticHero::MoveForward(float Value) { if (Controller && FMath::Abs(Value) > KINDA_SMALL_NUMBER) AddMovementInput(FRotationMatrix(Controller->GetControlRotation()).GetUnitAxis(EAxis::X), Value); }
void AMysticHero::MoveRight(float Value) { if (Controller && FMath::Abs(Value) > KINDA_SMALL_NUMBER) AddMovementInput(FRotationMatrix(Controller->GetControlRotation()).GetUnitAxis(EAxis::Y), Value); }
void AMysticHero::StartJump() { Jump(); }
void AMysticHero::Attack()
{
    if (!GetWorld()) return;
    FVector Start = GetActorLocation() + FVector(0,0,55);
    FVector End = Start + GetActorForwardVector() * AttackRange;
    FCollisionShape Shape = FCollisionShape::MakeSphere(AttackRadius);
    FCollisionQueryParams Params(SCENE_QUERY_STAT(MysticMelee), false, this);
    FHitResult Hit;
    if (GetWorld()->SweepSingleByChannel(Hit, Start, End, FQuat::Identity, ECC_Pawn, Shape, Params))
    {
        if (AActor* Target = Hit.GetActor())
        {
            FVector Impulse = GetActorForwardVector() * 500.f + FVector(0,0,180.f);
            if (UPrimitiveComponent* Body = Cast<UPrimitiveComponent>(Target->GetRootComponent())) Body->AddImpulse(Impulse, NAME_None, true);
        }
    }
    DrawDebugSphere(GetWorld(), End, AttackRadius, 16, FColor::Orange, false, .25f);
}
