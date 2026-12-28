#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class MysticHuntSceneBuilder
{
    static MysticHuntSceneBuilder()
    {
        EditorApplication.delayCall += () =>
        {
            if (!System.IO.File.Exists("Assets/Scenes/Starter.unity")) Build();
        };
    }

    [MenuItem("Mystic Hunt/Build Starter Scene")]
    public static void Build()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
        ground.name = "ForestGround";
        ground.transform.localScale = new Vector3(18,1,18);
        ground.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(.16f,.24f,.17f));

        var light = new GameObject("Sun").AddComponent<Light>();
        light.type = LightType.Directional;
        light.intensity = 1.25f;
        light.transform.rotation = Quaternion.Euler(48,-32,0);
        RenderSettings.ambientLight = new Color(.42f,.48f,.52f);
        RenderSettings.fog = true;
        RenderSettings.fogColor = new Color(.40f,.49f,.47f);
        RenderSettings.fogMode = FogMode.Exponential;
        RenderSettings.fogDensity = .006f;

        var hero = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        hero.name = "Hero";
        hero.transform.position = new Vector3(0,1.05f,0);
        Object.DestroyImmediate(hero.GetComponent<CapsuleCollider>());
        var cc = hero.AddComponent<CharacterController>();
        cc.height = 1.9f; cc.radius = .38f; cc.center = new Vector3(0,.95f,0);
        hero.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(.20f,.36f,.48f));
        var cameraRoot = new GameObject("CameraRoot").transform;
        cameraRoot.SetParent(hero.transform,false);
        cameraRoot.localPosition = new Vector3(0,1.2f,0);
        var cameraObject = new GameObject("Main Camera");
        cameraObject.tag = "MainCamera";
        var cam = cameraObject.AddComponent<Camera>();
        cam.fieldOfView = 62;
        cameraObject.transform.position = new Vector3(0,4.2f,-6.5f);
        cameraObject.transform.LookAt(hero.transform.position + Vector3.up*1.1f);
        var motor = hero.AddComponent<HeroMotor>();
        hero.AddComponent<MeleeCombat>();
        motor.cameraRoot = cameraObject.transform;
        for (int i=0;i<6;i++)
        {
            float a=i*Mathf.PI/3f, r=7f;
            var enemy=GameObject.CreatePrimitive(PrimitiveType.Capsule);
            enemy.name="TrainingBeast";
            enemy.transform.position=new Vector3(Mathf.Cos(a)*r,1f,Mathf.Sin(a)*r);
            enemy.GetComponent<Renderer>().sharedMaterial=MakeMaterial(new Color(.42f,.16f,.13f));
            var rb=enemy.AddComponent<Rigidbody>(); rb.isKinematic=true;
            enemy.AddComponent<SimpleDamageable>();
        }

        for(int i=0;i<42;i++)
        {
            float a=i*2.39996f, r=Random.Range(8f,72f);
            Vector3 p=new Vector3(Mathf.Cos(a)*r,0,Mathf.Sin(a)*r);
            var tree=GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            tree.name="ForestTree";
            tree.transform.position=p+Vector3.up*2.2f;
            tree.transform.localScale=new Vector3(.45f,2.2f,.45f);
            tree.GetComponent<Renderer>().sharedMaterial=MakeMaterial(new Color(.25f,.16f,.10f));
            var crown=GameObject.CreatePrimitive(PrimitiveType.Sphere);
            crown.name="TreeCanopy";
            crown.transform.position=p+Vector3.up*5.2f;
            crown.transform.localScale=Vector3.one*3.1f;
            crown.GetComponent<Renderer>().sharedMaterial=MakeMaterial(new Color(.12f,.27f,.16f));
        }
        for(int i=0;i<26;i++)
        {
            float a=i*2.4f, r=Random.Range(5f,68f);
            var rock=GameObject.CreatePrimitive(PrimitiveType.Sphere);
            rock.name="ForestRock";
            rock.transform.position=new Vector3(Mathf.Cos(a)*r,.45f,Mathf.Sin(a)*r);
            rock.transform.localScale=new Vector3(Random.Range(.5f,1.5f),Random.Range(.35f,.8f),Random.Range(.5f,1.4f));
            rock.GetComponent<Renderer>().sharedMaterial=MakeMaterial(new Color(.28f,.30f,.27f));
        }
        var ui = new GameObject("MobileControls");
        ui.AddComponent<MobileTouchControls>().motor = motor;
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
        PlayerSettings.activeInputHandler = PlayerSettings.ActiveInputHandler.Both;
        EditorBuildSettings.scenes = new[]{new EditorBuildSettingsScene("Assets/Scenes/Starter.unity",true)};
        EditorSceneManager.SaveScene(scene,"Assets/Scenes/Starter.unity");
        AssetDatabase.SaveAssets();
        Debug.Log("Mystic Hunt starter scene created with mobile controls, melee hit detection and six training beasts. Replace proxy meshes with production GLB assets.");
    }

    static Material MakeMaterial(Color color)
    {
        var shader=Shader.Find("Universal Render Pipeline/Lit");
        if(shader==null) shader=Shader.Find("Standard");
        var material=new Material(shader); material.color=color; return material;
    }
}
#endif
