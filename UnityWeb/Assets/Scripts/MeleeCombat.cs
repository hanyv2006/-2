using UnityEngine;

public class MeleeCombat : MonoBehaviour
{
    public float damage = 30f;
    public float reach = 1.8f;
    public float radius = .85f;
    public float cooldown = .48f;
    float nextAttack;
    public void Attack()
    {
        if (Time.time < nextAttack) return;
        nextAttack = Time.time + cooldown;
        Vector3 center = transform.position + Vector3.up * 1.05f + transform.forward * reach * .55f;
        Collider[] hits = Physics.OverlapSphere(center, radius, ~0, QueryTriggerInteraction.Ignore);
        foreach (var hit in hits)
        {
            if (hit.transform.root == transform.root) continue;
            var target = hit.GetComponentInParent<IDamageable>();
            if (target != null) target.TakeDamage(damage, transform.forward);
        }
    }
}
