using UnityEngine;
using UnityEngine.EventSystems;

public class MobileTouchControls : MonoBehaviour
{
    public HeroMotor motor;
    public float joystickRadius = 86f;
    Vector2 stick;
    int stickFinger = -1;
    float yaw, pitch = 12f;
    bool runHeld;
    Camera cam;

    void Start() { cam = Camera.main; if (cam) { Vector3 e=cam.transform.eulerAngles; yaw=e.y; } }

    void Update()
    {
        stick = Vector2.zero;
        for (int i=0;i<Input.touchCount;i++)
        {
            Touch t=Input.GetTouch(i);
            if (t.position.x < Screen.width*.48f)
            {
                if (t.phase==TouchPhase.Began && stickFinger==-1) stickFinger=t.fingerId;
                if (t.fingerId==stickFinger)
                {
                    Vector2 center=new Vector2(Screen.width*.18f,Screen.height*.22f);
                    stick=Vector2.ClampMagnitude((t.position-center)/joystickRadius,1f);
                    if (t.phase==TouchPhase.Ended || t.phase==TouchPhase.Canceled) stickFinger=-1;
                }
            }
            else if (t.phase==TouchPhase.Moved && !EventSystem.current)
            {
                yaw += t.deltaPosition.x*.12f;
                pitch = Mathf.Clamp(pitch-t.deltaPosition.y*.08f,-5f,45f);
            }
            else if (t.phase==TouchPhase.Moved && EventSystem.current && !EventSystem.current.IsPointerOverGameObject(t.fingerId))
            {
                yaw += t.deltaPosition.x*.12f;
                pitch = Mathf.Clamp(pitch-t.deltaPosition.y*.08f,-5f,45f);
            }
        }
        if (motor) motor.SetMoveInput(stick);
        if (cam && motor)
        {
            Vector3 pivot=motor.transform.position+Vector3.up*1.35f;
            Quaternion rot=Quaternion.Euler(pitch,yaw,0);
            cam.transform.position=pivot+rot*new Vector3(0,1.0f,-6.2f);
            cam.transform.LookAt(pivot);
        }
    }

    void OnGUI()
    {
        float s=Mathf.Clamp(Screen.width/900f,.65f,1.25f), d=116*s;
        GUI.color=new Color(1,1,1,.5f);
        GUI.Box(new Rect(Screen.width*.18f-d*.5f,Screen.height*.78f-d*.5f,d,d),"移动");
        GUI.color=Color.white;
        if (GUI.Button(new Rect(Screen.width-132*s,Screen.height-138*s,104*s,104*s),"攻击")) motor?.QueueAttack();
        if (GUI.Button(new Rect(Screen.width-255*s,Screen.height-98*s,94*s,64*s),"跳跃")) motor?.QueueJump();
        bool next=GUI.Toggle(new Rect(Screen.width-145*s,Screen.height-245*s,110*s,54*s),runHeld,"奔跑");
        if(next!=runHeld){runHeld=next;motor?.SetRunHeld(runHeld);}
    }
}
