using UnityEngine;

public class MeleeHitbox : MonoBehaviour
{
    public float damage = 25f;
    public float activeSeconds = 0.16f;
    public LayerMask targetLayers;
    public Vector3 halfExtents = new Vector3(0.55f, 0.65f, 0.85f);
    bool active;
    float timer;
    readonly Collider[] hits = new Collider[24];

    public void BeginAttack()
    {
        active = true;
        timer = activeSeconds;
    }

    void FixedUpdate()
    {
        if (!active) return;
        timer -= Time.fixedDeltaTime;
        int count = Physics.OverlapBoxNonAlloc(transform.position, halfExtents, hits, transform.rotation, targetLayers, QueryTriggerInteraction.Ignore);
        for (int i = 0; i < count; i++)
        {
            var receiver = hits[i].GetComponentInParent<IDamageable>();
            if (receiver != null) receiver.TakeDamage(damage, transform.forward);
            hits[i] = null;
        }
        if (timer <= 0f) active = false;
    }

    void OnDrawGizmosSelected()
    {
        Gizmos.matrix = Matrix4x4.TRS(transform.position, transform.rotation, Vector3.one);
        Gizmos.DrawWireCube(Vector3.zero, halfExtents * 2f);
    }
}

public interface IDamageable
{
    void TakeDamage(float amount, Vector3 impulseDirection);
}
