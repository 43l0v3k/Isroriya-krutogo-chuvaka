using UnityEngine;

namespace Istoriya.UnityGame
{
    [RequireComponent(typeof(Rigidbody))]
    public class VehicleController : MonoBehaviour
    {
        private Rigidbody body;
        private PlayerController driver;
        private void Awake()
        {
            body = GetComponent<Rigidbody>();
            body.centerOfMass = new Vector3(0, -0.25f, 0);
        }
        public void Enter(PlayerController player) { driver = player; }
        public void Exit() { driver = null; }
        private void FixedUpdate()
        {
            if (driver == null) return;
            float steer = Input.GetAxis("Horizontal");
            float throttle = Input.GetAxis("Vertical");
            float forwardSpeed = Vector3.Dot(body.velocity, transform.forward);
            body.AddForce(transform.forward * throttle * 4200f, ForceMode.Force);
            body.AddForce(-transform.right * steer * forwardSpeed * 2.2f, ForceMode.Force);
            body.velocity = Vector3.ClampMagnitude(body.velocity, 24f);
            if (body.velocity.sqrMagnitude > 1f)
                body.MoveRotation(body.rotation * Quaternion.Euler(0, steer * 55f * Time.fixedDeltaTime, 0));
        }
    }
}