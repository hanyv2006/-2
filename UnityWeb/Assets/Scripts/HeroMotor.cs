using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class HeroMotor : MonoBehaviour
{
    [Header("Movement")]
    public float walkSpeed = 4.2f;
    public float runSpeed = 6.2f;
    public float jumpHeight = 1.35f;
    public float gravity = -22f;
    public Transform cameraRoot;
    public Animator animator;

    CharacterController controller;
    MeleeCombat melee;
    Vector2 moveInput;
    Vector3 verticalVelocity;
    bool runHeld, jumpQueued, attackQueued;

    void Awake()
    {
        controller = GetComponent<CharacterController>();
        melee = GetComponent<MeleeCombat>();
    }

    public void SetMoveInput(Vector2 value) => moveInput = Vector2.ClampMagnitude(value, 1f);
    public void SetRunHeld(bool value) => runHeld = value;
    public void QueueJump() => jumpQueued = true;
    public void QueueAttack() => attackQueued = true;

    void Update()
    {
        float dt = Time.deltaTime;
        Vector3 forward = cameraRoot ? Vector3.ProjectOnPlane(cameraRoot.forward, Vector3.up).normalized : Vector3.forward;
        Vector3 right = cameraRoot ? Vector3.ProjectOnPlane(cameraRoot.right, Vector3.up).normalized : Vector3.right;
        Vector3 wish = right * moveInput.x + forward * moveInput.y;
        if (wish.sqrMagnitude > 1f) wish.Normalize();

        if (controller.isGrounded && verticalVelocity.y < 0f) verticalVelocity.y = -2f;
        bool didJump = jumpQueued && controller.isGrounded;
        if (didJump) verticalVelocity.y = Mathf.Sqrt(jumpHeight * -2f * gravity);
        jumpQueued = false;
        verticalVelocity.y += gravity * dt;

        controller.Move((wish * (runHeld ? runSpeed : walkSpeed) + verticalVelocity) * dt);
        if (wish.sqrMagnitude > .01f)
            transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(wish), 12f * dt);

        if (attackQueued)
        {
            melee?.Attack();
            if (animator) animator.SetTrigger("Attack");
        }
        if (animator)
        {
            animator.SetFloat("MoveSpeed", wish.magnitude * (runHeld ? 1f : .68f), .12f, dt);
            if (didJump) animator.SetTrigger("Jump");
        }
        attackQueued = false;
    }
}
