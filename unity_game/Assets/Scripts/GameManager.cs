using System.Collections.Generic;
using UnityEngine;

namespace Istoriya.UnityGame
{
    public class GameManager : MonoBehaviour
    {
        public static GameManager I { get; private set; }
        public int Money { get; private set; } = 850;
        public int Reputation { get; private set; } = 0;
        public int ArinaTrust { get; private set; } = 0;
        public int SofiaTrust { get; private set; } = 0;
        public int CucumberRelations { get; private set; } = -1;
        public bool HasApartment { get; private set; }
        public bool HasBicycle { get; private set; }
        public bool SpeakerQuestDone { get; private set; }
        public bool MetArina { get; private set; }
        public bool MetSofia { get; private set; }
        public string LastChoice { get; private set; } = "Пока не выбрано";
        public string Notice { get; private set; } = "Добро пожаловать в Южный";
        private float noticeTimer;
        private readonly HashSet<string> completed = new HashSet<string>();
        private PlayerController player;

        private void Awake()
        {
            if (I != null && I != this) { Destroy(gameObject); return; }
            I = this;
            Application.targetFrameRate = 60;
            QualitySettings.vSyncCount = 1;
            WorldBuilder.Build();
            var playerObject = new GameObject("Демьян | Player");
            playerObject.transform.position = new Vector3(0, 1.2f, -8);
            player = playerObject.AddComponent<PlayerController>();
            playerObject.AddComponent<ThirdPersonCamera>();
            BuildStarterCar();
            Show("Гуляй по району. Подойди к людям и нажми E.");
        }

        private void Update()
        {
            if (noticeTimer > 0) noticeTimer -= Time.deltaTime;
            if (Input.GetKeyDown(KeyCode.F5)) SaveGame();
            if (Input.GetKeyDown(KeyCode.F9)) LoadGame();
        }

        private void BuildStarterCar()
        {
            var car = GameObject.CreatePrimitive(PrimitiveType.Cube);
            car.name = "Синий автомобиль";
            car.transform.position = new Vector3(5, 0.65f, -5);
            car.transform.localScale = new Vector3(2.05f, 0.62f, 4.15f);
            var blue = WorldBuilder.MakeMaterial(new Color(0.035f, 0.16f, 0.62f), 0.72f, 0.62f);
            var glass = WorldBuilder.MakeMaterial(new Color(0.08f, 0.18f, 0.24f), 0.4f, 0.8f);
            car.GetComponent<Renderer>().sharedMaterial = blue;
            var body = car.AddComponent<Rigidbody>();
            body.mass = 1100;
            body.constraints = RigidbodyConstraints.FreezeRotationX | RigidbodyConstraints.FreezeRotationZ;
            AddCarPart(car.transform, PrimitiveType.Cube, "Cabin", new Vector3(0, 0.55f, -0.12f), new Vector3(1.62f, 0.72f, 2.05f), glass);
            for (int side = -1; side <= 1; side += 2)
                for (int axle = -1; axle <= 1; axle += 2)
                    AddCarPart(car.transform, PrimitiveType.Cylinder, "Wheel", new Vector3(side * 1.02f, -0.12f, axle * 1.32f),
                        new Vector3(0.38f, 0.19f, 0.38f), WorldBuilder.MakeMaterial(new Color(0.035f, 0.04f, 0.045f)));
            car.AddComponent<VehicleController>();
            car.AddComponent<Interactable>().Configure("Сесть за руль", () => player.ToggleVehicle(car.GetComponent<VehicleController>()));
        }

        private void AddCarPart(Transform parent, PrimitiveType type, string partName, Vector3 localPosition, Vector3 scale, Material material)
        {
            var part = GameObject.CreatePrimitive(type);
            part.name = partName; part.transform.SetParent(parent, false);
            part.transform.localPosition = localPosition; part.transform.localScale = scale;
            if (type == PrimitiveType.Cylinder) part.transform.localRotation = Quaternion.Euler(0, 0, 90);
            var collider = part.GetComponent<Collider>();
            if (collider != null) Destroy(collider);
            part.GetComponent<Renderer>().sharedMaterial = material;
        }

        public bool Spend(int amount)
        {
            if (amount < 0 || Money < amount) { Show("Не хватает денег."); return false; }
            Money -= amount; return true;
        }

        public void Earn(int amount, string reason)
        {
            Money += amount;
            Reputation = Mathf.Clamp(Reputation + 1, -100, 100);
            Show(reason + ": +" + amount + " ₽");
        }

        public void BuyApartment()
        {
            if (HasApartment) { Show("У тебя уже есть квартира."); return; }
            if (!Spend(12000)) return;
            HasApartment = true;
            LastChoice = "Купил квартиру";
            Show("Квартира куплена. Теперь есть своё место.");
        }

        public void BuyBicycle()
        {
            if (HasBicycle) { Show("Велосипед уже куплен."); return; }
            if (!Spend(1800)) return;
            HasBicycle = true;
            Show("Теперь у тебя есть велосипед!");
        }

        public void Talk(string person)
        {
            switch (person)
            {
                case "Арсений":
                    Show(SpeakerQuestDone ? "Арсений: ну что, куда поедем?" : "Арсений: колонка пропала. Поможешь разобраться?");
                    break;
                case "Игорь":
                    if (!SpeakerQuestDone) {
                        SpeakerQuestDone = true; CucumberRelations += 1; Reputation += 2;
                        Earn(450, "Помог разобраться с историей колонки");
                        Show("Игорь признался, что взял колонку без спроса. Вы всё вернули.");
                    } else Show("Игорь: давай без старых разборок.");
                    break;
                case "Арина":
                    MetArina = true; ArinaTrust += 1; Show("Арина: спасибо, что зашёл. Может, прогуляемся?");
                    break;
                case "София":
                    MetSofia = true; SofiaTrust += 1; Show("София: давно хотела с тобой поговорить.");
                    break;
                case "Продавец":
                    Show("Магазин: работа на сегодня — помочь с доставкой. Нажми E ещё раз у стойки.");
                    break;
                case "Подработка":
                    Earn(300, "Подработка выполнена");
                    break;
                case "Классный выбор":
                    LastChoice = "Помирился с огуречным кланом";
                    CucumberRelations += 2; Reputation += 2;
                    Show("Ты извинился. Теперь отношения с ребятами лучше.");
                    break;
                default: Show("Вы поговорили."); break;
            }
        }

        public void ChooseRelationship(string choice)
        {
            LastChoice = choice;
            if (choice == "Арина") { ArinaTrust += 3; SofiaTrust -= 1; }
            else { SofiaTrust += 3; ArinaTrust -= 1; }
            Show("Ты выбрал: " + choice + ". Отношения изменились — это повлияет на следующие события.");
        }

        public void Show(string message) { Notice = message; noticeTimer = 5f; }

        private void SaveGame()
        {
            PlayerPrefs.SetInt("money", Money);
            PlayerPrefs.SetInt("rep", Reputation);
            PlayerPrefs.SetInt("arina", ArinaTrust);
            PlayerPrefs.SetInt("sofia", SofiaTrust);
            PlayerPrefs.SetInt("apartment", HasApartment ? 1 : 0);
            PlayerPrefs.SetInt("bike", HasBicycle ? 1 : 0);
            PlayerPrefs.SetInt("speaker", SpeakerQuestDone ? 1 : 0);
            PlayerPrefs.SetString("choice", LastChoice);
            PlayerPrefs.Save();
            Show("Сохранение готово.");
        }

        private void LoadGame()
        {
            if (!PlayerPrefs.HasKey("money")) { Show("Сохранений пока нет."); return; }
            Money = PlayerPrefs.GetInt("money", 850);
            Reputation = PlayerPrefs.GetInt("rep");
            ArinaTrust = PlayerPrefs.GetInt("arina");
            SofiaTrust = PlayerPrefs.GetInt("sofia");
            HasApartment = PlayerPrefs.GetInt("apartment") == 1;
            HasBicycle = PlayerPrefs.GetInt("bike") == 1;
            SpeakerQuestDone = PlayerPrefs.GetInt("speaker") == 1;
            LastChoice = PlayerPrefs.GetString("choice", "Пока не выбрано");
            Show("Сохранение загружено.");
        }

        private void OnGUI()
        {
            GUI.skin.label.fontSize = 17;
            GUI.skin.box.fontSize = 16;
            GUI.skin.button.fontSize = 16;
            GUI.color = Color.white;
            GUI.Box(new Rect(18, 18, 290, 100), "ИСТОРИЯ КРУТОГО ЧУВАКА");
            GUI.Label(new Rect(34, 52, 250, 28), "Деньги: " + Money.ToString("N0") + " ₽");
            GUI.Label(new Rect(34, 78, 250, 28), "Репутация: " + Reputation);
            GUI.Box(new Rect(Screen.width - 320, 18, 300, 112), "ТВОЯ ИСТОРИЯ");
            GUI.Label(new Rect(Screen.width - 302, 52, 270, 24), "Квартира: " + (HasApartment ? "есть" : "нет"));
            GUI.Label(new Rect(Screen.width - 302, 78, 270, 24), "Арина: " + ArinaTrust + " | София: " + SofiaTrust);
            GUI.Label(new Rect(Screen.width - 302, 104, 270, 24), "Выбор: " + LastChoice);
            if (noticeTimer > 0)
            {
                GUI.Box(new Rect(Screen.width / 2 - 300, Screen.height - 105, 600, 70), Notice);
            }
            if (MetArina && MetSofia && LastChoice == "Пока не выбрано")
            {
                GUI.Box(new Rect(Screen.width / 2 - 210, 145, 420, 108), "С кем хочешь провести больше времени?");
                if (GUI.Button(new Rect(Screen.width / 2 - 190, 185, 180, 48), "Пойти с Ариной")) ChooseRelationship("Арина");
                if (GUI.Button(new Rect(Screen.width / 2 + 10, 185, 180, 48), "Пойти с Софией")) ChooseRelationship("София");
            }
            GUI.Label(new Rect(20, Screen.height - 32, 900, 24), "WASD — движение   Shift — бег   Мышь — камера   E — действие   F — выйти из машины   F5/F9 — сохранение");
        }
    }
}