using UnityEngine;

namespace Istoriya.UnityGame
{
    public class ThirdPersonCamera : MonoBehaviour
    {
        private Transform target;
        private PlayerController player;
        private float pitch = 14f;
        private float yaw;
        private void Start()
        {
            player = GetComponent<PlayerController>();
            target = transform;
            yaw = transform.eulerAngles.y;
            Cursor.lockState = CursorLockMode.Locked;
            Cursor.visible = false;
        }
        private void LateUpdate()
        {
            if (player != null)
                target = player.InVehicle ? player.CurrentVehicle.transform : transform;
            if (target == null) return;

            if (Input.GetKeyDown(KeyCode.Escape))
            {
                Cursor.lockState = CursorLockMode.None;
                Cursor.visible = true;
            }
            if (Input.GetMouseButtonDown(0))
            {
                Cursor.lockState = CursorLockMode.Locked;
                Cursor.visible = false;
            }
            if (Cursor.lockState == CursorLockMode.Locked)
            {
                yaw += Input.GetAxis("Mouse X") * 2.5f;
                pitch -= Input.GetAxis("Mouse Y") * 1.8f;
                pitch = Mathf.Clamp(pitch, -12, 55);
            }
            Quaternion rotation = Quaternion.Euler(pitch, yaw, 0);
            Vector3 focus = target.position + Vector3.up * (player != null && player.InVehicle ? 1.8f : 1.45f);
            Vector3 desired = focus - rotation * Vector3.forward * (player != null && player.InVehicle ? 7f : 5.2f);
            if (Physics.SphereCast(focus, 0.2f, (desired - focus).normalized, out RaycastHit hit, 7f))
                desired = focus + (desired - focus).normalized * Mathf.Max(0.6f, hit.distance - 0.15f);
            if (Camera.main == null)
            {
                var cameraObject = new GameObject("Main Camera");
                cameraObject.tag = "MainCamera";
                cameraObject.AddComponent<Camera>();
                cameraObject.AddComponent<AudioListener>();
            }
            var cam = Camera.main.transform;
            cam.position = Vector3.Lerp(cam.position, desired, 14f * Time.deltaTime);
            cam.rotation = Quaternion.Slerp(cam.rotation, rotation, 14f * Time.deltaTime);
        }
    }
}