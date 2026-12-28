using UnityEngine;
#if ENABLE_INPUT_SYSTEM
using UnityEngine.InputSystem;
#endif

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
    Vector2 moveInput;
    Vector3 verticalVelocity;
    bool runHeld;
    bool jumpQueued;
    bool attackQueued;

    void Awake() => controller = GetComponent<CharacterController>();

    // Connect a mobile virtual joystick to SetMoveInput and UI buttons to the other methods.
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

        float speed = runHeld ? runSpeed : walkSpeed;
        controller.Move((wish * speed + verticalVelocity) * dt);
        if (wish.sqrMagnitude > 0.01f) transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(wish), 12f * dt);

        if (animator)
        {
            animator.SetFloat("MoveSpeed", wish.magnitude * (runHeld ? 1f : 0.68f), 0.12f, dt);
            if (didJump) animator.SetTrigger("Jump");
            if (attackQueued) animator.SetTrigger("Attack");
        }
        attackQueued = false;
    }
}
