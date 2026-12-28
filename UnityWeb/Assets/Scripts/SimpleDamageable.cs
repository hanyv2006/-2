using UnityEngine;

public class SimpleDamageable : MonoBehaviour, IDamageable
{
    public float health = 100f;
    public Rigidbody body;
    public void TakeDamage(float amount, Vector3 impulseDirection)
    {
        health -= amount;
        if(body) body.AddForce(impulseDirection * 5f, ForceMode.Impulse);
        if(health <= 0f) Destroy(gameObject);
    }
}
