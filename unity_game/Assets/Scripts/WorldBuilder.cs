using UnityEngine;

namespace Istoriya.UnityGame
{
    public static class WorldBuilder
    {
        public static Material MakeMaterial(Color color, float metallic = 0f, float smoothness = 0.25f)
        {
            var shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) shader = Shader.Find("Standard");
            var material = new Material(shader);
            material.color = color;
            if (material.HasProperty("_Metallic")) material.SetFloat("_Metallic", metallic);
            if (material.HasProperty("_Smoothness")) material.SetFloat("_Smoothness", smoothness);
            return material;
        }

        private static void Cube(string name, Vector3 pos, Vector3 scale, Material mat)
        {
            var obj = GameObject.CreatePrimitive(PrimitiveType.Cube);
            obj.name = name; obj.transform.position = pos; obj.transform.localScale = scale;
            obj.GetComponent<Renderer>().sharedMaterial = mat;
        }

        public static void Build()
        {
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Trilight;
            RenderSettings.ambientSkyColor = new Color(0.38f, 0.52f, 0.68f);
            RenderSettings.ambientEquatorColor = new Color(0.48f, 0.46f, 0.38f);
            RenderSettings.ambientGroundColor = new Color(0.2f, 0.2f, 0.18f);
            RenderSettings.fog = true;
            RenderSettings.fogColor = new Color(0.68f, 0.75f, 0.8f);
            RenderSettings.fogDensity = 0.0025f;

            var sun = new GameObject("South | Late Afternoon Sun").AddComponent<Light>();
            sun.type = LightType.Directional; sun.intensity = 1.35f;
            sun.transform.rotation = Quaternion.Euler(42, -32, 0);
            sun.shadows = LightShadows.Soft;

            var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.name = "Terrain | Южный"; ground.transform.localScale = new Vector3(18, 1, 18);
            ground.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.27f, 0.34f, 0.23f));

            var asphalt = MakeMaterial(new Color(0.12f, 0.14f, 0.16f), 0.05f, 0.35f);
            var concrete = MakeMaterial(new Color(0.52f, 0.53f, 0.5f));
            var cream = MakeMaterial(new Color(0.78f, 0.69f, 0.52f));
            var white = MakeMaterial(new Color(0.78f, 0.81f, 0.82f));
            var glass = MakeMaterial(new Color(0.12f, 0.3f, 0.42f), 0.45f, 0.8f);
            var green = MakeMaterial(new Color(0.12f, 0.28f, 0.14f));
            var road = GameObject.CreatePrimitive(PrimitiveType.Cube);
            road.name = "Main road"; road.transform.position = new Vector3(0, 0.04f, 0);
            road.transform.localScale = new Vector3(13, 0.12f, 110);
            road.GetComponent<Renderer>().sharedMaterial = asphalt;
            for (int i = -5; i <= 5; i++)
                Cube("Road marking", new Vector3(0, 0.12f, i * 9), new Vector3(0.12f, 0.02f, 4), concrete);

            // Courtyard blocks: buildings have real volume, windows, entrances and balconies.
            Building("ЖК История | корпус 1", new Vector3(-19, 0, 8), cream, glass);
            Building("ЖК История | корпус 2", new Vector3(19, 0, 18), white, glass);
            Building("ЖК История 2 | корпус 1", new Vector3(-21, 0, -35), white, glass);
            Building("Школа", new Vector3(25, 0, -32), cream, glass);
            Cube("Sidewalk west", new Vector3(-9, 0.12f, 0), new Vector3(3, 0.2f, 100), concrete);
            Cube("Sidewalk east", new Vector3(9, 0.12f, 0), new Vector3(3, 0.2f, 100), concrete);

            for (int i = 0; i < 24; i++)
            {
                float z = -45 + i * 4.1f;
                Tree(new Vector3(-13 - (i % 2) * 2, 0, z), green);
                Tree(new Vector3(13 + (i % 3), 0, z + 1.5f), green);
            }

            Npc("Арсений", new Vector3(-4, 1, 5), new Color(0.25f, 0.48f, 0.78f), "Арсений");
            Npc("Игорь", new Vector3(4, 1, 8), new Color(0.7f, 0.35f, 0.25f), "Игорь");
            Npc("Арина", new Vector3(-7, 1, -13), new Color(0.72f, 0.3f, 0.48f), "Арина");
            Npc("София", new Vector3(7, 1, -15), new Color(0.45f, 0.34f, 0.72f), "София");

            var job = GameObject.CreatePrimitive(PrimitiveType.Cube);
            job.name = "Подработка | магазин"; job.transform.position = new Vector3(-5, 0.7f, -24);
            job.transform.localScale = new Vector3(2, 1.4f, 2);
            job.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.15f, 0.42f, 0.32f));
            job.AddComponent<Interactable>().Configure("Взять подработку", () => GameManager.I.Talk("Подработка"));

            var apartment = GameObject.CreatePrimitive(PrimitiveType.Cube);
            apartment.name = "Объявление о квартире"; apartment.transform.position = new Vector3(5, 1, -24);
            apartment.transform.localScale = new Vector3(1.2f, 2, 0.25f);
            apartment.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.9f, 0.72f, 0.24f));
            apartment.AddComponent<Interactable>().Configure("Купить квартиру — 12 000 ₽", () => GameManager.I.BuyApartment());

            var bike = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            bike.name = "Велосипед в магазине"; bike.transform.position = new Vector3(0, 0.65f, -27);
            bike.transform.localScale = new Vector3(0.6f, 0.65f, 0.6f);
            bike.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.8f, 0.18f, 0.08f));
            bike.AddComponent<Interactable>().Configure("Купить велосипед — 1 800 ₽", () => GameManager.I.BuyBicycle());
        }

        private static void Building(string name, Vector3 p, Material wall, Material window)
        {
            Cube(name, p + new Vector3(0, 9, 0), new Vector3(13, 18, 12), wall);
            for (int floor = 0; floor < 6; floor++)
                for (int side = -1; side <= 1; side++)
                {
                    Cube("Window", p + new Vector3(side * 3.7f, 2.2f + floor * 2.7f, -6.08f),
                        new Vector3(1.5f, 1.55f, 0.08f), window);
                    Cube("Balcony", p + new Vector3(side * 3.7f, 1.55f + floor * 2.7f, -6.55f),
                        new Vector3(2, 0.15f, 0.8f), MakeMaterial(new Color(0.35f, 0.37f, 0.38f), 0.55f));
                }
            Cube("Entrance", p + new Vector3(0, 1.1f, -6.15f), new Vector3(2.2f, 2.2f, 0.2f), window);
        }

        private static void Tree(Vector3 p, Material leaves)
        {
            var trunk = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            trunk.transform.position = p + Vector3.up;
            trunk.transform.localScale = new Vector3(0.22f, 1.2f, 0.22f);
            trunk.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.28f, 0.18f, 0.1f));
            var crown = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            crown.transform.position = p + Vector3.up * 3.1f;
            crown.transform.localScale = new Vector3(2.3f, 2.7f, 2.3f);
            crown.GetComponent<Renderer>().sharedMaterial = leaves;
        }

        private static void Npc(string name, Vector3 p, Color color, string key)
        {
            var npc = new GameObject("NPC | " + name);
            npc.transform.position = p;
            var capsule = npc.AddComponent<CapsuleCollider>();
            capsule.height = 1.9f; capsule.radius = 0.38f; capsule.center = new Vector3(0, 0.95f, 0);
            var outfit = MakeMaterial(color, 0, 0.3f);
            var skin = MakeMaterial(new Color(0.72f, 0.53f, 0.4f));
            NpcPart(npc.transform, PrimitiveType.Cube, "Torso", new Vector3(0, 1.05f, 0), new Vector3(0.62f, 0.72f, 0.34f), outfit);
            NpcPart(npc.transform, PrimitiveType.Sphere, "Head", new Vector3(0, 1.68f, 0), new Vector3(0.28f, 0.32f, 0.28f), skin);
            NpcPart(npc.transform, PrimitiveType.Capsule, "Left arm", new Vector3(-0.39f, 1.02f, 0), new Vector3(0.16f, 0.42f, 0.16f), outfit);
            NpcPart(npc.transform, PrimitiveType.Capsule, "Right arm", new Vector3(0.39f, 1.02f, 0), new Vector3(0.16f, 0.42f, 0.16f), outfit);
            NpcPart(npc.transform, PrimitiveType.Capsule, "Left leg", new Vector3(-0.15f, 0.42f, 0), new Vector3(0.19f, 0.44f, 0.19f), MakeMaterial(new Color(0.13f, 0.15f, 0.18f)));
            NpcPart(npc.transform, PrimitiveType.Capsule, "Right leg", new Vector3(0.15f, 0.42f, 0), new Vector3(0.19f, 0.44f, 0.19f), MakeMaterial(new Color(0.13f, 0.15f, 0.18f)));
            npc.AddComponent<Interactable>().Configure("Поговорить: " + name, () => GameManager.I.Talk(key));
        }

        private static void NpcPart(Transform parent, PrimitiveType type, string partName, Vector3 localPosition,
            Vector3 scale, Material material)
        {
            var part = GameObject.CreatePrimitive(type);
            part.name = partName;
            part.transform.SetParent(parent, false);
            part.transform.localPosition = localPosition;
            part.transform.localScale = scale;
            var collider = part.GetComponent<Collider>();
            if (collider != null) Object.Destroy(collider);
            part.GetComponent<Renderer>().sharedMaterial = material;
        }
    }
}