using UnityEngine;

public class MobileTouchControls : MonoBehaviour
{
    public HeroMotor motor;
    public float joystickRadius = 76f;
    Vector2 stick;
    int stickFinger = -1;
    float yaw;
    float pitch = 12f;
    Camera cam;

    void Start() { cam = Camera.main; }

    void Update()
    {
        stick = Vector2.zero;
        for(int i=0;i<Input.touchCount;i++)
        {
            Touch t=Input.GetTouch(i);
            if(t.position.x < Screen.width*.48f)
            {
                if(t.phase==TouchPhase.Began && stickFinger==-1) stickFinger=t.fingerId;
                if(t.fingerId==stickFinger)
                {
                    Vector2 center=new Vector2(Screen.width*.18f,Screen.height*.22f);
                    stick=Vector2.ClampMagnitude((t.position-center)/joystickRadius,1f);
                    if(t.phase==TouchPhase.Ended || t.phase==TouchPhase.Canceled) stickFinger=-1;
                }
            }
            else if(t.phase==TouchPhase.Moved)
            {
                yaw += t.deltaPosition.x*.12f;
                pitch = Mathf.Clamp(pitch-t.deltaPosition.y*.08f,-5f,45f);
            }
        }
        if(motor) motor.SetMoveInput(stick);
        if(cam && motor)
        {
            Vector3 pivot=motor.transform.position+Vector3.up*1.35f;
            Quaternion rot=Quaternion.Euler(pitch,yaw,0);
            cam.transform.position=pivot+rot*new Vector3(0,1.0f,-6.2f);
            cam.transform.LookAt(pivot);
        }
    }

    void OnGUI()
    {
        float s=Mathf.Clamp(Screen.width/900f,.65f,1.25f);
        float d=120*s;
        GUI.color=new Color(1,1,1,.45f);
        GUI.Box(new Rect(Screen.width*.18f-d*.5f,Screen.height*.78f-d*.5f,d,d),"MOVE");
        GUI.color=Color.white;
        if(GUI.Button(new Rect(Screen.width-150*s,Screen.height-150*s,105*s,105*s),"ATTACK")) motor?.QueueAttack();
        if(GUI.Button(new Rect(Screen.width-270*s,Screen.height-105*s,95*s,65*s),"JUMP")) motor?.QueueJump();
        if(GUI.Button(new Rect(Screen.width-155*s,Screen.height-270*s,100*s,65*s),"RUN")) motor?.SetRunHeld(true);
    }
}
