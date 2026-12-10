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
        private Renderer[] bodyRenderers;
        public bool InVehicle => vehicle != null;
        public VehicleController CurrentVehicle => vehicle;

        private void Awake()
        {
            controller = GetComponent<CharacterController>();
            controller.height = 1.8f;
            controller.radius = 0.34f;
            controller.center = new Vector3(0, 0.9f, 0);
            yaw = transform.eulerAngles.y;
            BuildPlaceholderCharacter();
        }

        private void BuildPlaceholderCharacter()
        {
            // A temporary articulated-looking human silhouette, not a flat marker.
            var renderers = new System.Collections.Generic.List<Renderer>();
            Material jacket = WorldBuilder.MakeMaterial(new Color(0.12f, 0.22f, 0.42f), 0, 0.28f);
            Material trousers = WorldBuilder.MakeMaterial(new Color(0.12f, 0.14f, 0.18f), 0, 0.2f);
            Material skin = WorldBuilder.MakeMaterial(new Color(0.72f, 0.52f, 0.38f), 0, 0.25f);
            AddPart(PrimitiveType.Capsule, "Jacket", new Vector3(0, 0.98f, 0), new Vector3(0.72f, 0.62f, 0.38f), jacket, renderers);
            AddPart(PrimitiveType.Sphere, "Head", new Vector3(0, 1.66f, 0.02f), new Vector3(0.27f, 0.31f, 0.27f), skin, renderers);
            AddPart(PrimitiveType.Capsule, "Left arm", new Vector3(-0.43f, 0.98f, 0), new Vector3(0.19f, 0.48f, 0.19f), jacket, renderers);
            AddPart(PrimitiveType.Capsule, "Right arm", new Vector3(0.43f, 0.98f, 0), new Vector3(0.19f, 0.48f, 0.19f), jacket, renderers);
            AddPart(PrimitiveType.Capsule, "Left leg", new Vector3(-0.17f, 0.42f, 0), new Vector3(0.23f, 0.48f, 0.23f), trousers, renderers);
            AddPart(PrimitiveType.Capsule, "Right leg", new Vector3(0.17f, 0.42f, 0), new Vector3(0.23f, 0.48f, 0.23f), trousers, renderers);
            bodyRenderers = renderers.ToArray();
        }

        private void AddPart(PrimitiveType type, string partName, Vector3 localPosition, Vector3 scale,
            Material material, System.Collections.Generic.List<Renderer> renderers)
        {
            var part = GameObject.CreatePrimitive(type);
            part.name = partName;
            part.transform.SetParent(transform, false);
            part.transform.localPosition = localPosition;
            part.transform.localScale = scale;
            var collider = part.GetComponent<Collider>();
            if (collider != null) Destroy(collider);
            var renderer = part.GetComponent<Renderer>();
            renderer.sharedMaterial = material;
            renderers.Add(renderer);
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
            if (vehicle != null || car == null) return;
            vehicle = car;
            vehicle.Enter(this);
            controller.enabled = false;
            foreach (var renderer in bodyRenderers) renderer.enabled = false;
        }

        private void ExitVehicle()
        {
            Vector3 exit = vehicle.transform.position + vehicle.transform.right * 2.2f + Vector3.up * 0.2f;
            vehicle.Exit();
            transform.position = exit;
            controller.enabled = true;
            foreach (var renderer in bodyRenderers) renderer.enabled = true;
            vehicle = null;
        }
    }
}