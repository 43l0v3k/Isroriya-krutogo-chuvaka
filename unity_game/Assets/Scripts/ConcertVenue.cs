using System.Collections;
using UnityEngine;

namespace Istoriya.UnityGame
{
    public static class ConcertVenue
    {
        private static bool built;
        private static Material neon, dark, stageMat;
        public static void Build()
        {
            if (built) return;
            built = true;
            neon = WorldBuilder.MakeMaterial(new Color(0.02f, 0.85f, 0.28f), 0.15f, 0.85f);
            if (neon.HasProperty("_EmissionColor")) { neon.EnableKeyword("_EMISSION"); neon.SetColor("_EmissionColor", new Color(0.02f, 1.4f, 0.16f)); }
            dark = WorldBuilder.MakeMaterial(new Color(0.035f, 0.045f, 0.055f), 0.35f, 0.6f);
            stageMat = WorldBuilder.MakeMaterial(new Color(0.12f, 0.13f, 0.16f), 0.25f, 0.5f);
            Cube("Концертная площадка", new Vector3(0, .12f, 49), new Vector3(34, .25f, 28), dark);
            Cube("Сцена", new Vector3(0, 1.1f, 58), new Vector3(18, 2, 5), stageMat);
            Cube("Задник сцены", new Vector3(0, 5.1f, 60.2f), new Vector3(17, 7, .35f), dark);
            Cube("LED экран", new Vector3(0, 5.2f, 59.95f), new Vector3(12, 4.7f, .12f), neon);
            for (int i = -1; i <= 1; i += 2)
            {
                Cube("Сценическая колонна", new Vector3(i * 9.5f, 4.2f, 59), new Vector3(.5f, 8, .5f), neon);
                var lightObj = new GameObject("Прожектор концерта");
                lightObj.transform.position = new Vector3(i * 7.5f, 8, 55);
                var light = lightObj.AddComponent<Light>();
                light.type = LightType.Spot; light.range = 30; light.spotAngle = 48;
                light.intensity = 0; light.color = i < 0 ? new Color(.2f, 1f, .45f) : new Color(.35f, .55f, 1f);
                lightObj.AddComponent<ConcertSpotlight>();
            }
            for (int row = 0; row < 4; row++)
                for (int col = -5; col <= 5; col++)
                    MakeGuest(new Vector3(col * 1.45f, 0, 43 - row * 2.2f), row * 11 + col + 5);
            var marker = GameObject.CreatePrimitive(PrimitiveType.Cube);
            marker.name = "Афиша концерта";
            marker.transform.position = new Vector3(-12, 1.4f, 42);
            marker.transform.localScale = new Vector3(1.3f, 2.8f, .18f);
            marker.GetComponent<Renderer>().sharedMaterial = neon;
            marker.AddComponent<Interactable>().Configure("Начать концерт • оригинальный электронный рок", StartShow);
        }

        private static void StartShow()
        {
            var host = GameObject.Find("ISTORIYA_GAME_ROOT");
            if (host != null && host.GetComponent<ConcertShow>() == null) host.AddComponent<ConcertShow>().Begin();
            if (GameManager.I != null) GameManager.I.Show("Концерт начался! Свет, сцена и музыка включены.");
        }

        private static void Cube(string name, Vector3 pos, Vector3 scale, Material mat)
        {
            var o = GameObject.CreatePrimitive(PrimitiveType.Cube);
            o.name = name; o.transform.position = pos; o.transform.localScale = scale;
            o.GetComponent<Renderer>().sharedMaterial = mat;
        }

        private static void MakeGuest(Vector3 p, int seed)
        {
            var guest = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            guest.name = "Зритель концерта";
            guest.transform.position = p + Vector3.up * .9f;
            guest.transform.localScale = new Vector3(.48f, .9f, .48f);
            var r = guest.GetComponent<Renderer>();
            r.sharedMaterial = WorldBuilder.MakeMaterial(Color.HSVToRGB(Mathf.Abs(seed * .137f) % 1f, .45f, .65f));
        }
    }

    public class ConcertSpotlight : MonoBehaviour
    {
        private Light lamp;
        private void Awake() { lamp = GetComponent<Light>(); }
        private void Update()
        {
            if (lamp == null) return;
            bool active = GameObject.FindObjectOfType<ConcertShow>() != null;
            lamp.intensity = Mathf.Lerp(lamp.intensity, active ? 5.5f : 0f, Time.deltaTime * 2f);
            transform.rotation = Quaternion.Euler(35 + Mathf.Sin(Time.time * 1.4f) * 18f, Mathf.Sin(Time.time * .8f) * 42f, 0);
        }
    }

    public class ConcertShow : MonoBehaviour
    {
        private AudioSource source;
        public void Begin()
        {
            if (source != null) return;
            source = gameObject.AddComponent<AudioSource>();
            source.clip = MakeOriginalLoop();
            source.loop = true; source.volume = .35f; source.spatialBlend = 0; source.Play();
        }

        private AudioClip MakeOriginalLoop()
        {
            const int rate = 22050, seconds = 8;
            int count = rate * seconds;
            var samples = new float[count];
            for (int i = 0; i < count; i++)
            {
                float t = (float)i / rate;
                float beat = t % .5f;
                float kick = Mathf.Exp(-beat * 18f) * Mathf.Sin(2 * Mathf.PI * (58f - beat * 25f) * t) * .42f;
                float bass = Mathf.Sin(2 * Mathf.PI * 55f * t) * .10f;
                float pulse = Mathf.Sin(2 * Mathf.PI * 110f * t) * .045f * (beat < .22f ? 1f : .25f);
                float grit = (Mathf.Sin(2 * Mathf.PI * 330f * t) + Mathf.Sin(2 * Mathf.PI * 494f * t)) * .025f;
                float fade = Mathf.Clamp01(Mathf.Min(t * 12f, (seconds - t) * 12f));
                samples[i] = Mathf.Clamp((kick + bass + pulse + grit) * fade, -.8f, .8f);
            }
            var clip = AudioClip.Create("Original Neon Rock Loop", count, 1, rate, false);
            clip.SetData(samples, 0);
            return clip;
        }
    }
}