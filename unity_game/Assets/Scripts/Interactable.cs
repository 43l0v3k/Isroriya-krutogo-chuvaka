using System;
using UnityEngine;

namespace Istoriya.UnityGame
{
    public class Interactable : MonoBehaviour
    {
        private string prompt = "Взаимодействовать";
        private Action action;
        public void Configure(string label, Action callback) { prompt = label; action = callback; }
        public void Use() { action?.Invoke(); }
        private void OnDrawGizmosSelected() { Gizmos.color = Color.yellow; Gizmos.DrawWireSphere(transform.position, 2.4f); }
    }
}