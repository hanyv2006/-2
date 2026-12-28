using UnityEngine;

public class WorldBootstrap : MonoBehaviour
{
    [Header("Prototype world")]
    public int seed = 2301;
    public int propCount = 180;
    public float worldRadius = 90f;
    public GameObject treePrefab;
    public GameObject rockPrefab;

    void Start()
    {
        Random.InitState(seed);
        for (int i = 0; i < propCount; i++)
        {
            float a = Random.value * Mathf.PI * 2f;
            float r = Mathf.Sqrt(Random.value) * worldRadius;
            Vector3 p = new Vector3(Mathf.Cos(a) * r, 0f, Mathf.Sin(a) * r);
            GameObject prefab = Random.value > 0.25f ? treePrefab : rockPrefab;
            if (!prefab) continue;
            GameObject prop = Instantiate(prefab, p, Quaternion.Euler(0, Random.value * 360f, 0), transform);
            float scale = Random.Range(0.75f, 1.45f);
            prop.transform.localScale *= scale;
        }
    }
}
