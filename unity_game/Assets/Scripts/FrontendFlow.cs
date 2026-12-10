using System.Collections;
using UnityEngine;

namespace Istoriya.UnityGame
{
    public class FrontendFlow : MonoBehaviour
    {
        private bool started;
        private bool showSettings;
        private GUIStyle titleStyle, subtitleStyle, buttonStyle, smallStyle;
        private Texture2D black;
        private float pulse;

        private void Awake()
        {
            Application.targetFrameRate = 60;
            QualitySettings.vSyncCount = 1;
            black = new Texture2D(1, 1);
            black.SetPixel(0, 0, Color.black);
            black.Apply();
            Cursor.lockState = CursorLockMode.None;
            Cursor.visible = true;
        }

        private void Update() { pulse += Time.unscaledDeltaTime; }

        private void OnGUI()
        {
            if (started) return;
            if (titleStyle == null)
            {
                titleStyle = new GUIStyle(GUI.skin.label) { alignment = TextAnchor.MiddleCenter, fontSize = Mathf.Clamp(Screen.width / 17, 34, 76), fontStyle = FontStyle.Bold };
                titleStyle.normal.textColor = new Color(0.55f, 1f, 0.72f);
                subtitleStyle = new GUIStyle(GUI.skin.label) { alignment = TextAnchor.MiddleCenter, fontSize = 18, wordWrap = true };
                subtitleStyle.normal.textColor = new Color(0.78f, 0.88f, 0.83f);
                buttonStyle = new GUIStyle(GUI.skin.button) { fontSize = 21, fontStyle = FontStyle.Bold };
                smallStyle = new GUIStyle(subtitleStyle) { fontSize = 13 };
            }
            GUI.DrawTexture(new Rect(0, 0, Screen.width, Screen.height), black);
            float glow = 0.72f + Mathf.Sin(pulse * 2.2f) * 0.12f;
            GUI.color = new Color(0.05f, glow, 0.32f, 0.24f);
            GUI.DrawTexture(new Rect(Screen.width * .08f, Screen.height * .24f, Screen.width * .84f, 4), Texture2D.whiteTexture);
            GUI.color = Color.white;
            GUI.Label(new Rect(0, Screen.height * .20f, Screen.width, 110), "ИСТОРИЯ КРУТОГО ЧУВАКА", titleStyle);
            GUI.Label(new Rect(0, Screen.height * .34f, Screen.width, 36), "ЮЖНЫЙ • UNITY EDITION", subtitleStyle);
            GUI.Label(new Rect(0, Screen.height * .43f, Screen.width, 54),
                "Открытый мир. Друзья. Выборы. Истории, которые меняют район.", subtitleStyle);
            float w = Mathf.Min(340, Screen.width * .72f);
            float x = (Screen.width - w) * .5f;
            if (!showSettings)
            {
                if (GUI.Button(new Rect(x, Screen.height * .58f, w, 52), "НОВАЯ ИГРА", buttonStyle)) StartGame();
                if (GUI.Button(new Rect(x, Screen.height * .58f + 62, w, 44), "ПРОДОЛЖИТЬ", buttonStyle)) StartGame();
                if (GUI.Button(new Rect(x, Screen.height * .58f + 116, w, 40), "НАСТРОЙКИ", buttonStyle)) showSettings = true;
            }
            else
            {
                GUI.Label(new Rect(x, Screen.height * .57f, w, 40), "Графика настраивается в Unity Quality Settings.", subtitleStyle);
                if (GUI.Button(new Rect(x, Screen.height * .65f, w, 48), "НАЗАД", buttonStyle)) showSettings = false;
            }
            GUI.Label(new Rect(0, Screen.height - 42, Screen.width, 24), "РАННЯЯ РАЗРАБОТЧЕСКАЯ СБОРКА • СОХРАНЕНИЯ ПОКА НЕ ПОДКЛЮЧЕНЫ К МЕНЮ", smallStyle);
        }

        private void StartGame()
        {
            if (started) return;
            started = true;
            Cursor.lockState = CursorLockMode.Locked;
            Cursor.visible = false;
            gameObject.AddComponent<GameManager>();
            ConcertVenue.Build();
            gameObject.AddComponent<CutsceneDirector>().PlayOpening();
        }
    }
}