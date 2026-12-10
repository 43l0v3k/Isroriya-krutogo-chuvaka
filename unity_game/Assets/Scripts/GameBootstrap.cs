using UnityEngine;

namespace Istoriya.UnityGame
{
    public static class GameBootstrap
    {
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void StartGame()
        {
            if (Object.FindFirstObjectByType<GameManager>() != null ||
                Object.FindFirstObjectByType<FrontendFlow>() != null) return;
            var root = new GameObject("ISTORIYA_GAME_ROOT");
            Object.DontDestroyOnLoad(root);
            root.AddComponent<FrontendFlow>();
        }
    }
}