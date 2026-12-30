using System.Collections.Generic;
using HeliAttack.Sim;
using UnityEngine;
using UnityEngine.Rendering;

namespace HeliAttack.View
{
    public static class Boot
    {
        // Cała scena powstaje z kodu, więc wystarczy pusta scena i przycisk Play
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        static void Start() { if (!Object.FindObjectOfType<Director>()) new GameObject("Heli Attack 2").AddComponent<Director>(); }
    }

    public enum Screen2 { Menu, Game, Pause }

    public class Director : MonoBehaviour
    {
        class FoeView { public GameObject Root, Body, Top; public float DeadAt = -1, SmokeAt; }

        public Game Sim; public Level Level; public Screen2 State = Screen2.Menu; public string Chosen = "hawk"; public bool Sound = true; public Camera Cam;
        public float BannerT; public string BannerText = "", BannerSub = ""; public readonly List<Popup> Popups = new List<Popup>();
        public class Popup { public Vector3 At; public string Text; public float T; }

        Effects fx; Sfx sfx; HeliView heli; string heliId; Transform live; Vector3 focus; float shown = 16, lastMissile;
        readonly Dictionary<int, FoeView> foes = new Dictionary<int, FoeView>(); readonly Dictionary<int, GameObject> items = new Dictionary<int, GameObject>();
        readonly Dictionary<int, GameObject> shots = new Dictionary<int, GameObject>(); readonly Dictionary<string, Stack<GameObject>> spare = new Dictionary<string, Stack<GameObject>>();
        readonly HashSet<int> seen = new HashSet<int>(); readonly List<int> gone = new List<int>(); LineRenderer rope; Hud hud; readonly Dictionary<string, Mesh> tracers = new Dictionary<string, Mesh>();
        static readonly Vector3 CamDir = new Vector3(1, .86f, -1).normalized;

        void Awake()
        {
            Application.targetFrameRate = 60; Screen.sleepTimeout = SleepTimeout.NeverSleep; Input.multiTouchEnabled = true;
            QualitySettings.vSyncCount = 0; QualitySettings.shadows = ShadowQuality.All; QualitySettings.shadowDistance = 125; QualitySettings.shadowCascades = 1; QualitySettings.shadowResolution = ShadowResolution.VeryHigh; QualitySettings.shadowProjection = ShadowProjection.StableFit; QualitySettings.antiAliasing = 4; QualitySettings.pixelLightCount = 2;
            Models.Load(); Level = Level.Parse(Resources.Load<TextAsset>("desert").text);
            var world = new GameObject("world").transform; world.SetParent(transform, false);
            for (int i = 0; i < 20; i++) if (Models.Has("world" + i)) Models.Make("world" + i, world);
            Models.Make("ship", world); var w = Models.Make("water", world, Models.Water).GetComponent<MeshRenderer>(); w.shadowCastingMode = ShadowCastingMode.Off;
            live = new GameObject("live").transform; live.SetParent(transform, false);

            RenderSettings.skybox = null; RenderSettings.fog = false; RenderSettings.ambientMode = AmbientMode.Trilight; RenderSettings.ambientSkyColor = new Color(.60f, .57f, .55f); RenderSettings.ambientEquatorColor = new Color(.50f, .43f, .42f); RenderSettings.ambientGroundColor = new Color(.34f, .25f, .27f);
            foreach (var l in FindObjectsOfType<Light>()) l.enabled = false;
            var sun = new GameObject("sun").AddComponent<Light>(); sun.transform.SetParent(transform, false); sun.type = LightType.Directional; sun.color = new Color(1, .88f, .70f); sun.intensity = 1.15f; sun.shadows = LightShadows.Soft; sun.shadowStrength = .72f; sun.shadowBias = .06f; sun.shadowNormalBias = .3f;
            sun.transform.rotation = Quaternion.LookRotation(new Vector3(.36f, -.78f, .52f));
            foreach (var c in FindObjectsOfType<Camera>()) c.gameObject.SetActive(false);
            var cg = new GameObject("camera"); cg.transform.SetParent(transform, false); Cam = cg.AddComponent<Camera>(); cg.AddComponent<AudioListener>(); Cam.orthographic = true; Cam.nearClipPlane = .3f; Cam.farClipPlane = 170; Cam.clearFlags = CameraClearFlags.SolidColor; Cam.backgroundColor = new Color(.09f, .37f, .43f); Cam.allowHDR = false; Cam.allowMSAA = true;
            cg.transform.rotation = Quaternion.LookRotation(-CamDir);

            fx = new Effects(transform); sfx = new Sfx(transform); hud = new Hud(this);
            var rg = new GameObject("rope"); rg.transform.SetParent(transform, false); rope = rg.AddComponent<LineRenderer>(); rope.sharedMaterial = Models.Rope; rope.widthMultiplier = .1f; rope.positionCount = 2; rope.startColor = rope.endColor = new Color(.17f, .11f, .1f); rope.enabled = false;
            Chosen = PlayerPrefs.GetString("craft", "hawk"); Sound = PlayerPrefs.GetInt("sound", 1) == 1; AudioListener.volume = Sound ? 1 : 0; focus = MenuFocus() + Vector3.down * 6.4f;
        }

        Vector3 MenuFocus() { return Models.Pos(Level.PadX, Level.PadY + 1, Level.PadZ); }

        public void StartGame()
        {
            Clear(); PlayerPrefs.SetString("craft", Chosen); Sim = new Game(Level, Chosen, System.Environment.TickCount); State = Screen2.Game; focus = Models.Pos(Sim.Me.X, 4, Sim.Me.Z);
        }
        public void ToMenu() { Clear(); Sim = null; State = Screen2.Menu; }
        public void ToggleSound() { Sound = !Sound; AudioListener.volume = Sound ? 1 : 0; PlayerPrefs.SetInt("sound", Sound ? 1 : 0); }
        public void Pick(string id) { Chosen = id; PlayerPrefs.SetString("craft", id); if (Sim != null) Sim.Choose(id); }
        void Clear() { foreach (Transform t in live) Destroy(t.gameObject); foes.Clear(); items.Clear(); shots.Clear(); spare.Clear(); heli = null; heliId = null; fx.Clear(); rope.enabled = false; Popups.Clear(); BannerT = 0; }

        void OnApplicationPause(bool p) { if (p && State == Screen2.Game && Sim.Phase == Phase.Play) State = Screen2.Pause; }

        void Update()
        {
            float dt = Mathf.Min(Time.deltaTime, .1f);
            if (Input.GetKeyDown(KeyCode.Escape)) { if (State == Screen2.Game) State = Screen2.Pause; else if (State == Screen2.Pause) State = Screen2.Game; else Application.Quit(); } // Escape to także przycisk Wstecz w Androidzie
            if (State == Screen2.Game && Sim.Phase == Phase.Play)
            {
                hud.ReadInput(Sim); int n = Mathf.Max(1, Mathf.CeilToInt(dt * 55)); for (int i = 0; i < n; i++) { Sim.Update(dt / n); Consume(); }
            }
            string id = Sim != null ? Sim.Craft.Id : Chosen; if (id != heliId) { if (heli != null) Destroy(heli.Root.gameObject); heli = new HeliView(Level.Crafts.Find(c => c.Id == id), live); heliId = id; }
            if (Sim == null) { heli.Root.localPosition = Models.Pos(Level.PadX, Level.PadY, Level.PadZ); heli.Root.localRotation = Quaternion.Euler(0, Time.time * 18, 0); heli.Spin(.35f, dt); sfx.Rotor(.05f, .7f); }
            else
            {
                float t = State == Screen2.Pause ? 0 : dt; heli.Set(Sim.Me, Sim.Time); heli.Root.gameObject.SetActive(!Sim.Me.Wreck); heli.Spin(Sim.Me.Dead > 0 ? .45f : Sim.Me.Spin, t); Sync(t);
                sfx.Rotor(State == Screen2.Game && !Sim.Me.Wreck && Sim.Phase == Phase.Play ? .16f + .1f * Sim.Me.Spin : 0, .75f + .3f * Sim.Me.Spin * Sim.Craft.Hum);
            }
            fx.Update(dt); BannerT -= dt; for (int i = Popups.Count - 1; i >= 0; i--) { Popups[i].T += dt; if (Popups[i].T > 1) Popups.RemoveAt(i); }
            MoveCamera(dt);
        }

        void MoveCamera(float dt)
        {
            float aspect = (float)Screen.width / Screen.height, want; Vector3 to;
            if (Sim == null) { want = 9.5f; to = MenuFocus() - Cam.transform.right * aspect * 4.6f + Vector3.down * 6.4f; /* śmigłowiec nad kartami, po prawej */ }
            else
            {
                var m = Sim.Me; want = Mathf.Max(32, 27 / aspect) / 2; float k = Mathf.Min(1.2f, Sim.Shake); k = k * k * 1.1f; to = Models.Pos(m.X + m.Vx * .16f, 4 + Mathf.Clamp(m.Y - 9, -4, 8) * .5f, m.Z + m.Vz * .16f) + Random.insideUnitSphere * k;
            }
            focus = Vector3.Lerp(focus, to, 1 - Mathf.Exp(-9 * dt)); shown = Mathf.Lerp(shown, want, 1 - Mathf.Exp(-5 * dt)); Cam.orthographicSize = shown; Cam.transform.position = focus + CamDir * 72;
        }

        // ---------- zdarzenia z zasad gry ----------
        void Consume()
        {
            var me = Sim.Me;
            foreach (var e in Sim.Events)
            {
                var at = Models.Pos(e.X, e.Y, e.Z); float d = new Vector2(e.X - me.X, e.Z - me.Z).magnitude, near = Mathf.Clamp01(1 - d / 90), k = e.Size;
                switch (e.Fx)
                {
                    case Fx.Explosion: if (d < 90) fx.Explosion(at, k); sfx.Play("boom", Mathf.Min(.85f, .4f * k + .2f) * near, k > 1.5f ? .75f : k < .7f ? 1.4f : 1, .06f); break;
                    case Fx.Dust: fx.Dust(at, k); break;
                    case Fx.Splash: fx.Splash(at, k); break;
                    case Fx.Smoke: fx.Smoke(at, k); break;
                    case Fx.Spark: fx.Sparks(at, k); break;
                    case Fx.Muzzle: fx.Muzzle(at, k); break;
                    case Fx.Mark: fx.Mark(at, k); break;
                    case Fx.Gun: sfx.Play(k > 0 ? "cannon" : "gun", .22f); break; // działko i karabiny równie głośne
                    case Fx.Rocket: sfx.Play("rocket", .4f * near * Mathf.Min(1, k)); break;
                    case Fx.Shell: sfx.Play("shell", .4f * near); break;
                    case Fx.FoeGun: sfx.Play("foe", .16f * near); break;
                    case Fx.Ping: sfx.Play("ping", .18f, k > 1 ? .7f : 1); break;
                    case Fx.Good: sfx.Play("good", .4f); break;
                    case Fx.Click: sfx.Play("click", .3f); break;
                    case Fx.Text: Popups.Add(new Popup { At = at, Text = e.Text }); break;
                    case Fx.Banner: BannerText = e.Text; BannerSub = e.Sub ?? ""; BannerT = 3.2f; break;
                }
            }
            Sim.Events.Clear();
        }

        // ---------- obiekty na scenie ----------
        GameObject Take(string key)
        {
            if (spare.TryGetValue(key, out var s) && s.Count > 0) { var o = s.Pop(); o.SetActive(true); return o; }
            GameObject g;
            if (key == "missile") g = Models.Make("missile", live);
            else { g = new GameObject(key); g.transform.SetParent(live, false); g.AddComponent<MeshFilter>().sharedMesh = Tracer(key); var r = g.AddComponent<MeshRenderer>(); r.sharedMaterial = Models.Fire; r.shadowCastingMode = ShadowCastingMode.Off; r.receiveShadows = false; }
            g.name = key; return g;
        }
        void Give(GameObject g) { g.SetActive(false); if (!spare.TryGetValue(g.name, out var s)) spare[g.name] = s = new Stack<GameObject>(); s.Push(g); }

        Mesh Tracer(string key)
        {
            if (tracers.TryGetValue(key, out var m)) return m;
            float w = key == "b" ? .3f : key == "B" ? .5f : key == "e" ? .5f : .9f, l = key == "b" || key == "B" ? 2.2f : key == "t" ? 1.6f : 1.3f; Color32 c = key == "e" ? new Color32(255, 80, 40, 255) : key == "t" ? new Color32(255, 200, 60, 255) : new Color32(255, 235, 160, 255);
            m = new Mesh { name = key }; m.vertices = new[] { new Vector3(-w, 0, -l), new Vector3(-w, 0, l), new Vector3(w, 0, l), new Vector3(w, 0, -l), new Vector3(0, -w, -l), new Vector3(0, -w, l), new Vector3(0, w, l), new Vector3(0, w, -l) };
            var u = new[] { Vector2.zero, Vector2.up, Vector2.one, Vector2.right }; m.uv = new[] { u[0], u[1], u[2], u[3], u[0], u[1], u[2], u[3] }; m.colors32 = new[] { c, c, c, c, c, c, c, c }; m.triangles = new[] { 0, 1, 2, 0, 2, 3, 4, 5, 6, 4, 6, 7 }; m.RecalculateBounds(); return tracers[key] = m;
        }

        FoeView View(Foe f)
        {
            if (foes.TryGetValue(f.Id, out var v)) return v;
            v = new FoeView { Root = new GameObject(f.K.Name) }; v.Root.transform.SetParent(live, false); v.Body = Models.Make("f_" + f.K.Id, v.Root.transform);
            if (Models.Has("f_" + f.K.Id + "_t")) { v.Top = Models.Make("f_" + f.K.Id + "_t", v.Root.transform); v.Top.transform.localPosition = Models.Pos(f.K.TopX, f.K.TopY, f.K.TopZ); }
            foes[f.Id] = v; return v;
        }

        void Sync(float dt)
        {
            var me = Sim.Me;
            foreach (var f in Sim.Foes)
            {
                var v = View(f); bool on = Mathf.Abs(f.X - me.X) + Mathf.Abs(f.Z - me.Z) < 110; if (v.Root.activeSelf != on) v.Root.SetActive(on); if (!on) continue;
                var t = v.Root.transform; t.localPosition = Models.Pos(f.X, 0, f.Z); t.localRotation = Models.RotY(f.Yaw); t.localScale = Vector3.one * f.K.Scale * (f.Hit > 0 ? 1.05f : 1); if (v.Top) v.Top.transform.localRotation = Models.RotY(f.TopYaw);
            }
            foreach (var f in Sim.Wrecks)
            {
                var v = View(f);
                if (v.DeadAt < 0)
                {
                    v.DeadAt = Sim.Time; v.Root.transform.localScale = Vector3.one * f.K.Scale;
                    if (f.Freed) { Destroy(v.Body); v.Body = Models.Make("camp_open", v.Root.transform); }
                    else
                    {
                        foreach (var r in v.Root.GetComponentsInChildren<MeshRenderer>(true)) r.sharedMaterial = Models.Char;
                        if (v.Top) { v.Top.transform.localRotation = Models.RotY(f.TopYaw) * Models.RotZ(Random.Range(-.5f, .5f)); v.Top.transform.localPosition += Vector3.down * .15f; }
                        if (f.K.Fixed && f.K.Id != "aa" && f.K.Id != "flak") v.Root.transform.localScale = new Vector3(1, .42f, 1);
                    }
                }
                float age = Sim.Time - v.DeadAt; bool on = (f.K.Fixed || age < 14) && Mathf.Abs(f.X - me.X) + Mathf.Abs(f.Z - me.Z) < 110; if (v.Root.activeSelf != on) v.Root.SetActive(on);
                if (on && !f.Freed && dt > 0 && age < (f.K.Fixed ? 24 : 9) && Sim.Time > v.SmokeAt) { v.SmokeAt = Sim.Time + .13f; fx.Smoke(Models.Pos(f.X + Random.Range(-.6f, .6f), 1.2f, f.Z + Random.Range(-.6f, .6f)), f.K.Fixed ? 1.6f : 1.1f); }
            }

            seen.Clear();
            foreach (var i in Sim.Items)
            {
                seen.Add(i.Id); if (!items.TryGetValue(i.Id, out var g)) items[i.Id] = g = Models.Make("i_" + i.Kind, live);
                g.transform.localPosition = Models.Pos(i.X, i.Y, i.Z); if (i != Sim.Winch) g.transform.localRotation = Models.RotY(Sim.Time * .6f);
            }
            Remove(items, true);
            seen.Clear(); bool puff = dt > 0 && Sim.Time > lastMissile; if (puff) lastMissile = Sim.Time + .022f;
            foreach (var s in Sim.Shots)
            {
                seen.Add(s.Id); bool rocket = s.Kind == ShotKind.Light || s.Kind == ShotKind.Heavy || s.Kind == ShotKind.FoeMissile || s.Kind == ShotKind.ShoreMissile;
                if (!shots.TryGetValue(s.Id, out var g)) shots[s.Id] = g = Take(rocket ? "missile" : s.Kind == ShotKind.FoeBullet ? "e" : s.Kind == ShotKind.FoeShell ? "t" : s.Big ? "B" : "b");
                var p = Models.Pos(s.X, s.Y, s.Z); g.transform.localPosition = p; var d = Models.Pos(s.Vx, s.Vy, s.Vz); if (d.sqrMagnitude > .01f) g.transform.localRotation = Quaternion.LookRotation(-d); if (rocket && puff) fx.Trail(p, s.Kind == ShotKind.Light ? .8f : 1.2f);
            }
            Remove(shots, false);
            if (puff) foreach (var q in Sim.Flares) { var p = Models.Pos(q.X, q.Y, q.Z); fx.Muzzle(p, .9f); fx.Trail(p, .7f); }
            rope.enabled = Sim.Winch != null; if (Sim.Winch != null) { rope.SetPosition(0, Models.Pos(me.X, me.Y - .6f, me.Z)); rope.SetPosition(1, Models.Pos(Sim.Winch.X, Sim.Winch.Y + 1, Sim.Winch.Z)); }
        }

        void Remove(Dictionary<int, GameObject> d, bool destroy)
        {
            gone.Clear(); foreach (var k in d.Keys) if (!seen.Contains(k)) gone.Add(k);
            foreach (var k in gone) { if (destroy) Destroy(d[k]); else Give(d[k]); d.Remove(k); }
        }

        void OnGUI() { hud.Draw(); }
    }
}
