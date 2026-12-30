using System.Collections.Generic;
using HeliAttack.Sim;
using UnityEngine;

namespace HeliAttack.View
{
    /// Ekran gry i menu. Układ liczony w jednostkach o wysokości 360, potem skalowany do telefonu.
    public class Hud
    {
        class Btn { public string Id, Label; public Vector2 C; public float R; public int Finger = -1; public bool Down; }
        readonly Director d; readonly List<Btn> btns = new List<Btn>(); Btn gun, light, heavy, flare; int stick = -1; Vector2 stickC, stickV; float S = 1, W = 640, x0, x1; const float H = 360;
        readonly Font head, body; readonly Texture2D disc, ringTex; GUIStyle st; bool keys;
        static readonly Color Dark = new Color(.12f, .11f, .09f, .82f), Red = new Color(.88f, .23f, .14f), Gold = new Color(.94f, .69f, .24f), Cream = new Color(1, .95f, .86f), Teal = new Color(.31f, .82f, .77f), Lime = new Color(.65f, .85f, .39f), Olive = new Color(.29f, .32f, .22f, .92f);

        public Hud(Director dir)
        {
            d = dir; head = Resources.Load<Font>("Fonts/SairaStencilOne"); body = Resources.Load<Font>("Fonts/SairaSemiCondensed-Bold"); disc = Disc(false); ringTex = Disc(true);
            gun = Add("gun", "Ogień", 40); light = Add("light", "Lekkie", 28); heavy = Add("heavy", "Ciężkie", 28); flare = Add("flare", "Flary", 26);
        }
        Btn Add(string id, string label, float r) { var b = new Btn { Id = id, Label = label, R = r }; btns.Add(b); return b; }

        static Texture2D Disc(bool ring)
        {
            const int n = 128; var t = new Texture2D(n, n, TextureFormat.RGBA32, true); var p = new Color32[n * n];
            for (int y = 0; y < n; y++) for (int x = 0; x < n; x++) { float r = new Vector2(x + .5f - n / 2, y + .5f - n / 2).magnitude, a = Mathf.Clamp01(n / 2 - 1 - r); if (ring) a *= Mathf.Clamp01(r - n / 2 + 8); p[y * n + x] = new Color32(255, 255, 255, (byte)(a * 255)); }
            t.SetPixels32(p); t.wrapMode = TextureWrapMode.Clamp; t.Apply(true, true); return t;
        }

        void Layout()
        {
            S = Screen.height / H; W = Screen.width / S; var a = Screen.safeArea; x0 = a.xMin / S + 10; x1 = W - (Screen.width - a.xMax) / S - 10;
            gun.C = new Vector2(x1 - 46, H - 52); light.C = new Vector2(x1 - 122, H - 38); heavy.C = new Vector2(x1 - 112, H - 102); flare.C = new Vector2(x1 - 44, H - 126);
        }

        // ---------- sterowanie ----------
        public void ReadInput(Game g)
        {
            Layout(); foreach (var b in btns) b.Down = false; Vector2 v = Vector2.zero; bool stickHeld = false;
            for (int i = 0; i < Input.touchCount; i++)
            {
                var t = Input.GetTouch(i); var p = new Vector2(t.position.x / S, H - t.position.y / S); bool end = t.phase == TouchPhase.Ended || t.phase == TouchPhase.Canceled;
                if (t.phase == TouchPhase.Began)
                {
                    var b = btns.Find(q => (q != heavy || g.Craft.Heavy > 0) && (q.C - p).magnitude < q.R + 7);
                    if (b != null) b.Finger = t.fingerId; else if (p.x < W * .5f && p.y > 110 && stick < 0) { stick = t.fingerId; stickC = new Vector2(Mathf.Max(x0 + 50, p.x), Mathf.Min(H - 55, p.y)); }
                }
                foreach (var b in btns) if (b.Finger == t.fingerId) { if (end) b.Finger = -1; else b.Down = true; }
                if (stick == t.fingerId) { if (end) stick = -1; else { stickHeld = true; v = (p - stickC) / 42; if (v.magnitude > 1) v.Normalize(); } }
            }
            if (Input.touchCount == 0) { stick = -1; foreach (var b in btns) b.Finger = -1; }
            stickV = stickHeld ? v : Vector2.zero; v.y = -v.y; if (v.magnitude < .12f) v = Vector2.zero;
            keys = !Application.isMobilePlatform; g.FreeAim = false;
            if (keys) // komputer: WASD lub strzałki, mysz celuje
            {
                v += new Vector2((Input.GetKey(KeyCode.D) || Input.GetKey(KeyCode.RightArrow) ? 1 : 0) - (Input.GetKey(KeyCode.A) || Input.GetKey(KeyCode.LeftArrow) ? 1 : 0), (Input.GetKey(KeyCode.W) || Input.GetKey(KeyCode.UpArrow) ? 1 : 0) - (Input.GetKey(KeyCode.S) || Input.GetKey(KeyCode.DownArrow) ? 1 : 0));
                var ray = d.Cam.ScreenPointToRay(Input.mousePosition); if (Mathf.Abs(ray.direction.y) > .01f) { var p = ray.GetPoint((.5f - ray.origin.y) / ray.direction.y); g.FreeAim = true; g.MouseX = p.x; g.MouseZ = -p.z; }
                if (Input.GetMouseButton(0)) gun.Down = true; if (Input.GetKey(KeyCode.Space)) light.Down = true; if (Input.GetMouseButton(1) || Input.GetKey(KeyCode.Q)) heavy.Down = true; if (Input.GetKey(KeyCode.F)) flare.Down = true;
            }
            g.InX = v.x; g.InY = v.y; g.Fire = gun.Down; if (light.Down) g.FireLight(); if (heavy.Down) g.FireHeavy(); if (flare.Down) g.DropFlares();
        }

        // ---------- rysowanie ----------
        Rect R(float x, float y, float w, float h) { return new Rect(x * S, y * S, w * S, h * S); }
        void Box(float x, float y, float w, float h, Color c) { GUI.color = c; GUI.DrawTexture(R(x, y, w, h), Texture2D.whiteTexture); GUI.color = Color.white; }
        void Tex(Texture2D t, Vector2 c, float r, Color col) { GUI.color = col; GUI.DrawTexture(R(c.x - r, c.y - r, r * 2, r * 2), t); GUI.color = Color.white; }
        void Text(float x, float y, float w, float h, string s, float size, Color c, TextAnchor a = TextAnchor.UpperLeft, bool title = false, bool shadow = true)
        {
            st.font = title ? head : body; st.fontSize = Mathf.Max(8, Mathf.RoundToInt(size * S)); st.alignment = a;
            if (shadow) { st.normal.textColor = new Color(.1f, .06f, .05f, .85f * c.a); GUI.Label(R(x + .8f, y + 1.2f, w, h), s, st); }
            st.normal.textColor = c; GUI.Label(R(x, y, w, h), s, st);
        }
        bool Button(float x, float y, float w, float h, string s, Color c, float size = 17)
        {
            bool hit = GUI.Button(R(x, y, w, h), GUIContent.none, GUIStyle.none); Box(x, y, w, h, new Color(0, 0, 0, .45f)); Box(x + 1.5f, y + 1.5f, w - 3, h - 3, c); Box(x + 1.5f, y + 1.5f, w - 3, 2, new Color(1, 1, 1, .28f)); Text(x, y, w, h, s, size, Cream, TextAnchor.MiddleCenter, true); return hit;
        }

        public void Draw()
        {
            if (st == null) st = new GUIStyle { wordWrap = true, richText = false }; Layout(); var g = d.Sim;
            if (g == null) { Menu(); return; }
            if (g.Hurt > 0) Box(0, 0, W, H, new Color(.75f, .1f, .05f, g.Hurt * .28f));
            if (g.Phase == Phase.Play) Play(g);
            if (d.State == Screen2.Pause) { Box(0, 0, W, H, new Color(0, 0, 0, .55f)); Text(0, 60, W, 50, "Pauza", 38, Cream, TextAnchor.MiddleCenter, true); float x = W / 2 - 110; if (Button(x, 125, 220, 48, "Wróć do gry", Red)) d.State = Screen2.Game; if (Button(x, 183, 220, 42, d.Sound ? "Dźwięk: włączony" : "Dźwięk: wyłączony", Olive)) d.ToggleSound(); if (Button(x, 235, 220, 42, "Zakończ misję", Olive)) d.ToMenu(); return; }
            if (g.Phase == Phase.Pick) { Box(0, 0, W, H, new Color(0, 0, 0, .5f)); Text(x0 + 6, 12, 400, 40, "Wybierz śmigłowiec", 28, Cream, TextAnchor.UpperLeft, true); Cards(64); if (Button(W / 2 - 100, H - 62, 200, 48, "Startuj", Red, 22)) d.Pick(d.Chosen); }
            if (g.Phase == Phase.Won || g.Phase == Phase.Lost)
            {
                bool won = g.Phase == Phase.Won; Box(0, 0, W, H, new Color(0, 0, 0, .55f)); Text(0, 66, W, 50, won ? "Misja wykonana" : g.ShipHp <= 0 ? "Okręt zniszczony" : "Śmigłowiec stracony", 36, won ? Gold : Cream, TextAnchor.MiddleCenter, true);
                Text(0, 118, W, 60, "Punkty: " + g.Score + "\nZniszczone cele: " + g.Kills + ", uratowani: " + g.Saved, 18, Cream, TextAnchor.UpperCenter); if (Button(W / 2 - 110, 190, 220, 50, "Jeszcze raz", Red, 20)) d.StartGame(); else if (Button(W / 2 - 110, 250, 220, 42, "Menu", Olive)) d.ToMenu();
            }
        }

        void Menu()
        {
            Text(x0 + 6, 14, 600, 60, "HELI ATTACK 2", 46, Cream, TextAnchor.UpperLeft, true); Text(x0 + 8, 68, 420, 24, "Próbna wersja w Unity: Desert Impact", 16, Gold);
            Cards(100); if (Button(x0 + 6, H - 66, 200, 52, "Start", Red, 24)) d.StartGame(); else if (Button(x0 + 214, H - 62, 150, 44, d.Sound ? "Dźwięk: tak" : "Dźwięk: nie", Olive)) d.ToggleSound();
        }

        void Cards(float y)
        {
            var l = d.Level.Crafts; float w = Mathf.Min(128, (x1 - x0 - 8 * (l.Count - 1)) / l.Count), h = 178, x = d.Sim == null ? x0 + 6 : W / 2 - (w * l.Count + 8 * (l.Count - 1)) / 2;
            foreach (var c in l)
            {
                bool on = c.Id == d.Chosen; if (GUI.Button(R(x, y, w, h), GUIContent.none, GUIStyle.none)) d.Chosen = c.Id;
                if (on) Box(x - 2, y - 2, w + 4, h + 4, Cream); Box(x, y, w, h, new Color(.15f, .1f, .09f, on ? .97f : .82f)); Text(x + 8, y + 8, w - 12, 24, c.Name, 17, on ? Gold : Cream, TextAnchor.UpperLeft, true);
                Stat(x, y + 38, w, "Pancerz", 1.35f - c.Hurt); Stat(x, y + 57, w, "Paliwo", c.Tank / 200); Stat(x, y + 76, w, "Siła ognia", c.Damage / c.Rate / 12); Stat(x, y + 95, w, "Miejsca", c.Seats / 8f);
                Text(x + 8, y + 118, w - 12, 56, (c.Big ? "Ciężkie działko" : "Karabiny") + "\nLekkie: " + c.Light + "\nCiężkie: " + (c.Heavy > 0 ? c.Heavy.ToString() : "brak"), 13, Cream); x += w + 8;
            }
        }
        void Stat(float x, float y, float w, string n, float v) { Text(x + 8, y, w, 18, n, 13, Cream); float bw = w * .42f, bx = x + w - bw - 8; Box(bx, y + 6, bw, 7, new Color(1, 1, 1, .15f)); Box(bx, y + 6, bw * Mathf.Clamp01(v), 7, Teal); }

        void Bar(float y, string n, float v, Color c) { Text(x0 + 8, y, 60, 18, n, 13, Cream); Box(x0 + 62, y + 4, 92, 10, new Color(1, 1, 1, .14f)); Box(x0 + 62, y + 4, 92 * Mathf.Clamp01(v), 10, v < .25f ? Red : c); }

        void Play(Game g)
        {
            var m = g.Me; var c = g.Craft; var next = g.Next(); string goal = next == null ? "Wracaj na okręt" : next.Text + " " + (next.Need - g.Left(next)) + "/" + next.Need; bool shore = next != null && next.Tag == "shore";
            Box(x0, 8, 164, shore ? 118 : 100, Dark); Text(x0 + 8, 10, 90, 22, g.Score.ToString(), 18, Gold, TextAnchor.UpperLeft, true); Text(x0 + 60, 12, 98, 20, "Życia " + g.Lives + "  Ludzie " + m.Men + "/" + c.Seats, 12, Cream, TextAnchor.UpperRight);
            Bar(34, "Pancerz", m.Hp / 100, Lime); Bar(50, "Paliwo", m.Fuel / c.Tank, Teal); Text(x0 + 8, 69, 152, 36, goal, 13.5f, new Color(1, .42f, .32f)); if (shore) Bar(104, "Okręt", g.ShipHp / 100, Gold);
            if (d.State == Screen2.Game && g.Phase == Phase.Play && Button(x1 - 44, 8, 44, 34, "II", Olive)) d.State = Screen2.Pause;
            Radar(g); Arrow(g);

            foreach (var p in d.Popups) { var s = d.Cam.WorldToScreenPoint(p.At); Text(s.x / S - 100, H - s.y / S - 14 - p.T * 34, 200, 26, p.Text, 17, new Color(1, .93f, .7f, 1 - p.T * p.T), TextAnchor.MiddleCenter, true); }
            if (g.Lock != null && !m.Landed && m.Dead <= 0) { var s = d.Cam.WorldToScreenPoint(Models.Pos(g.Lock.X, 1.2f, g.Lock.Z)); float q = 15 * g.Lock.K.R / 2, sx = s.x / S, sy = H - s.y / S; Tex(ringTex, new Vector2(sx, sy), q + 6, new Color(1, .35f, .22f, .9f)); Box(sx - 16, sy - q - 14, 32, 4, new Color(0, 0, 0, .5f)); Box(sx - 16, sy - q - 14, 32 * Mathf.Clamp01(g.Lock.Hp / g.Lock.K.Hp), 4, Red); }
            if (d.BannerT > 0) { float a = Mathf.Clamp01(d.BannerT * 2); Text(W / 2 - 170, 12, 340, 34, d.BannerText, 25, new Color(1, .95f, .86f, a), TextAnchor.UpperCenter, true); Text(W / 2 - 170, 43, 340, 22, d.BannerSub, 15, new Color(1, .95f, .86f, a), TextAnchor.UpperCenter); }

            string w = m.Dead > 0 ? "" : g.MissileWarning ? "Rakieta! Odpal flary" : g.Winch != null ? "Wciągam…" : ""; if (w != "") { bool r = g.MissileWarning; Box(W / 2 - 95, 76, 190, 28, r ? Red : new Color(.12f, .45f, .42f, .95f)); Text(W / 2 - 95, 76, 190, 28, w, 16, Cream, TextAnchor.MiddleCenter); }
            string need = g.Shortage(); if (need != "") { int n = need.IndexOf('\n'); Box(W / 2 - 140, H - 58, 280, 48, new Color(.72f, .15f, .08f, .92f)); Text(W / 2 - 138, H - 57, 276, 24, need.Substring(0, n), 17, Cream, TextAnchor.MiddleCenter, true); Text(W / 2 - 138, H - 34, 276, 22, need.Substring(n + 1), 13, Cream, TextAnchor.MiddleCenter); }

            if (g.Phase != Phase.Play || d.State != Screen2.Game) return;
            if (!keys) { var sc = stick >= 0 ? stickC : new Vector2(x0 + 58, H - 66); Tex(disc, sc, 46, new Color(.1f, .1f, .08f, .4f)); Tex(ringTex, sc, 46, new Color(1, .95f, .86f, .55f)); Tex(disc, sc + stickV * 30, 20, new Color(.55f, .6f, .42f, .9f)); }
            Round(gun, Mathf.FloorToInt(m.Gun).ToString(), Red, m.Gun >= 1); Round(light, Mathf.FloorToInt(m.Light).ToString(), Olive, m.Light >= 1); if (c.Heavy > 0) Round(heavy, Mathf.FloorToInt(m.Heavy).ToString(), Olive, m.Heavy >= 1); Round(flare, m.FlareCd > 0 ? Mathf.CeilToInt(m.FlareCd) + " s" : "", Olive, m.FlareCd <= 0);
        }

        void Round(Btn b, string n, Color c, bool ok)
        {
            c.a = b.Down ? 1 : .85f; if (!ok) c = new Color(.25f, .24f, .22f, .75f); Tex(disc, b.C, b.R, c); Tex(ringTex, b.C, b.R, new Color(1, .95f, .86f, b.Down ? 1 : .6f)); float k = b.R / 40;
            if (n == "") Text(b.C.x - b.R, b.C.y - 10, b.R * 2, 20, b.Label, 13, Cream, TextAnchor.MiddleCenter); else { Text(b.C.x - b.R, b.C.y - 17 * k - 3, b.R * 2, 18, b.Label, 9 + 5 * k, Cream, TextAnchor.MiddleCenter); Text(b.C.x - b.R, b.C.y - 1, b.R * 2, 22, n, 11 + 8 * k, Cream, TextAnchor.MiddleCenter, true); }
        }

        // przeliczenie kierunku z planszy na kierunek na ekranie
        static Vector2 Dir(float dx, float dz) { return new Vector2(dx - dz, dx + dz) * .7071f; }

        void Radar(Game g)
        {
            var c = new Vector2(x1 - 92, 46); const float r = 38, range = 75; Tex(disc, c, r, new Color(.06f, .22f, .16f, .85f)); Tex(ringTex, c, r, new Color(.85f, .82f, .7f, .8f));
            foreach (var f in g.Foes) { var v = Dir(f.X - g.Me.X, f.Z - g.Me.Z) / range; if (v.magnitude > .92f) continue; Tex(disc, c + v * r, f.Tag != "" ? 3 : 2, f.Tag != "" ? new Color(1, .3f, .2f) : new Color(1, .75f, .55f)); }
            foreach (var i in g.Items) { var v = Dir(i.X - g.Me.X, i.Z - g.Me.Z) / range; if (v.magnitude < .92f) Tex(disc, c + v * r, 2, i.Kind == "man" ? Gold : Teal); } Tex(disc, c, 2.5f, Cream);
        }

        void Arrow(Game g)
        {
            float x, z; if (g.Me.Dead > 0 || !g.Target(out x, out z)) return; float dx = x - g.Me.X, dz = z - g.Me.Z, dist = Mathf.Sqrt(dx * dx + dz * dz); if (dist < 16) return;
            var v = Dir(dx, dz); v.y *= .62f; v.Normalize(); var p = new Vector2(W / 2, H / 2) + v * 100; for (int i = 0; i < 3; i++) Tex(disc, p + v * i * 9, 6 - i * 1.6f, new Color(1, .3f, .18f, .9f)); Text(p.x - 40 + v.x * 44, p.y - 10 + v.y * 34, 80, 20, Mathf.RoundToInt(dist) + " m", 13, Cream, TextAnchor.MiddleCenter);
        }
    }
}
