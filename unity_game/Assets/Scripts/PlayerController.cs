using UnityEngine;

namespace Istoriya.UnityGame
{
    [RequireComponent(typeof(CharacterController))]
    public class PlayerController : MonoBehaviour
    {
        private CharacterController controller;
        private float verticalVelocity;
        private float yaw;
        private VehicleController vehicle;
        public bool InVehicle => vehicle != null;

        private void Awake()
        {
            controller = GetComponent<CharacterController>();
            controller.height = 1.8f;
            controller.radius = 0.34f;
            controller.center = new Vector3(0, 0.9f, 0);
            yaw = transform.eulerAngles.y;
        }

        private void Update()
        {
            if (vehicle != null)
            {
                if (Input.GetKeyDown(KeyCode.F)) ExitVehicle();
                return;
            }

            yaw += Input.GetAxis("Mouse X") * 2.2f;
            transform.rotation = Quaternion.Euler(0, yaw, 0);
            float x = Input.GetAxisRaw("Horizontal");
            float z = Input.GetAxisRaw("Vertical");
            Vector3 direction = (transform.right * x + transform.forward * z).normalized;
            float speed = Input.GetKey(KeyCode.LeftShift) ? 7.2f : 4.5f;
            if (GameManager.I != null && GameManager.I.HasBicycle && Input.GetKey(KeyCode.B)) speed = 9f;

            if (controller.isGrounded && verticalVelocity < 0) verticalVelocity = -2f;
            if (controller.isGrounded && Input.GetKeyDown(KeyCode.Space)) verticalVelocity = 5.2f;
            verticalVelocity += Physics.gravity.y * Time.deltaTime;
            Vector3 motion = direction * speed;
            motion.y = verticalVelocity;
            controller.Move(motion * Time.deltaTime);
            if (direction.sqrMagnitude > 0.01f)
                transform.forward = Vector3.Slerp(transform.forward, direction, 12f * Time.deltaTime);

            if (Input.GetKeyDown(KeyCode.E)) Interact();
        }

        private void Interact()
        {
            var hits = Physics.OverlapSphere(transform.position + Vector3.up, 2.4f);
            Interactable nearest = null;
            float best = 2.5f;
            foreach (var hit in hits)
            {
                var item = hit.GetComponentInParent<Interactable>();
                if (item == null) continue;
                float d = Vector3.Distance(transform.position, item.transform.position);
                if (d < best) { best = d; nearest = item; }
            }
            if (nearest != null) nearest.Use();
            else GameManager.I.Show("Рядом нет того, с чем можно взаимодействовать.");
        }

        public void ToggleVehicle(VehicleController car)
        {
            if (vehicle != null) return;
            vehicle = car;
            vehicle.Enter(this);
            controller.enabled = false;
            gameObject.SetActive(false);
        }

        private void ExitVehicle()
        {
            Vector3 exit = vehicle.transform.position + vehicle.transform.right * 2.2f + Vector3.up;
            vehicle.Exit();
            transform.position = exit;
            gameObject.SetActive(true);
            controller.enabled = true;
            vehicle = null;
        }
    }
}