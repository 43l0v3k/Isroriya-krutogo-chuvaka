using System.Collections;
using UnityEngine;

namespace Istoriya.UnityGame
{
    public class CutsceneDirector : MonoBehaviour
    {
        private string caption = "";
        private float captionTimer;
        private Camera cam;
        private Vector3 savedPosition;
        private Quaternion savedRotation;

        public void PlayOpening() { StartCoroutine(Opening()); }

        private IEnumerator Opening()
        {
            yield return new WaitForSeconds(1.2f);
            cam = Camera.main;
            if (cam == null) yield break;
            savedPosition = cam.transform.position;
            savedRotation = cam.transform.rotation;
            yield return Shot("Южный. Обычный день, который скоро станет началом большой истории.", new Vector3(0, 10, -5), new Vector3(0, 1, 8), 3f);
            yield return Shot("Впереди дорога, переезд и новые люди. Но сначала — лагерь.", new Vector3(-10, 7, -15), new Vector3(0, 1, 0), 3f);
            yield return Shot("ИСТОРИЯ КРУТОГО ЧУВАКА", new Vector3(0, 5, -12), new Vector3(0, 1, 0), 2f);
            caption = "";
            cam.transform.position = savedPosition;
            cam.transform.rotation = savedRotation;
        }

        private IEnumerator Shot(string text, Vector3 position, Vector3 lookAt, float duration)
        {
            caption = text;
            Vector3 start = cam.transform.position;
            Quaternion startRot = cam.transform.rotation;
            Quaternion endRot = Quaternion.LookRotation(lookAt - position);
            float elapsed = 0;
            while (elapsed < duration)
            {
                elapsed += Time.deltaTime;
                float k = Mathf.SmoothStep(0, 1, elapsed / duration);
                cam.transform.position = Vector3.Lerp(start, position, k);
                cam.transform.rotation = Quaternion.Slerp(startRot, endRot, k);
                yield return null;
            }
            yield return new WaitForSeconds(1f);
        }

        private void OnGUI()
        {
            if (string.IsNullOrEmpty(caption)) return;
            var style = new GUIStyle(GUI.skin.box) { alignment = TextAnchor.MiddleCenter, fontSize = 21, wordWrap = true };
            style.normal.textColor = Color.white;
            GUI.Box(new Rect(Screen.width * .12f, Screen.height - 112, Screen.width * .76f, 74), caption, style);
        }
    }
}