using System;
using System.Collections.Generic;

namespace HeliAttack.Sim
{
    public enum Fx { Explosion, Dust, Splash, Smoke, Spark, Muzzle, Mark, Gun, Rocket, Shell, FoeGun, Ping, Good, Click, Text, Banner }
    public enum Phase { Play, Pick, Won, Lost }
    public enum ShotKind { Bullet, Light, Heavy, FoeBullet, FoeShell, FoeMissile, ShoreMissile }

    public struct Event { public Fx Fx; public float X, Y, Z, Size; public string Text, Sub; }

    public class Foe
    {
        public int Id; public Kind K; public string Tag = ""; public int Men;
        public float X, Z, Yaw, TopYaw, Hp, Cd, Speed, Hit, Tx, Tz, Stop, Nav, HomeX, HomeZ;
        public int Burst, From, To; public bool Dead, Freed;
    }
    public class Shot
    {
        public int Id; public ShotKind Kind; public float X, Y, Z, Vx, Vy, Vz, T, Damage, Speed, Ax, Az, StartZ;
        public bool Big; public Foe Target; public Flare Lure;
    }
    public class Flare { public int Id; public float X, Y, Z, Vx, Vy, Vz, T; }
    public class Item { public int Id; public string Kind; public float X, Y, Z, W, HomeX, HomeZ; }
    public class Goal { public string Text, Tag; public int Need; }

    public class Player
    {
        public float X, Y, Z, Vx, Vz, Yaw, Pitch, Roll, Spin, Hp, Fuel, Gun, Light, Heavy, Dead, GunCd, RocketCd, FlareCd, GunYaw, GunPitch;
        public int Men, Side = 1; public bool Landed, Flown, Wreck;
    }

    public class Game
    {
        // Granice planszy i okręt, te same co w Heli Attack
        public const float LimX = 120, MinZ = -402, MaxZ = 166, Step = 160, ShipX = 4, ShipZ = 152, Deck = 4.2f, LowFuel = 28, Reel = 2.4f;
        const float FoeDamage = 1.05f * .7f, FoeCooldown = .95f;
        const int MaxScore = 60000;

        public readonly Level L;
        public Craft Craft;
        public readonly Player Me = new Player();
        public readonly List<Foe> Foes = new List<Foe>(), Wrecks = new List<Foe>();
        public readonly List<Shot> Shots = new List<Shot>();
        public readonly List<Flare> Flares = new List<Flare>();
        public readonly List<Item> Items = new List<Item>();
        public readonly List<Goal> Goals = new List<Goal>();
        public readonly List<Obstacle> Obst = new List<Obstacle>();
        public readonly List<Event> Events = new List<Event>();
        public Phase Phase = Phase.Play;
        public int Score, Lives = 3, Saved, Kills;
        public float Time, ShipHp = 100, Shake, Hurt, AimX, AimY, AimZ;
        public Foe Lock; public Item Winch; public bool MissileWarning;
        // sterowanie: kierunek na ekranie (x w prawo, y w górę)
        public float InX, InY; public bool Fire;
        public bool FreeAim; public float MouseX, MouseZ; // na komputerze celownik idzie za myszą

        readonly Random rng; readonly List<int>[] roads; int ids, combo; float comboT, service, warnT, shieldT;

        public Game(Level level, string craft, int seed)
        {
            L = level; rng = new Random(seed); Craft = level.Crafts.Find(c => c.Id == craft) ?? level.Crafts[0];
            roads = new List<int>[L.Nodes.Count];
            for (int i = 0; i < roads.Length; i++) roads[i] = new List<int>();
            foreach (var e in L.Edges) { roads[e[0]].Add(e[1]); roads[e[1]].Add(e[0]); }
            Obst.AddRange(L.Obstacles);
            Goals.Add(new Goal { Text = "Obroń okręt: zniszcz wyrzutnie", Tag = "shore" });
            Goals.Add(new Goal { Text = "Zniszcz stacje radarowe", Tag = "radar" });
            Goals.Add(new Goal { Text = "Spal zbiorniki paliwa", Tag = "depot" });
            Goals.Add(new Goal { Text = "Zburz więzienie", Tag = "prison" });
            Goals.Add(new Goal { Text = "Zniszcz generatory", Tag = "gen" });
            Goals.Add(new Goal { Text = "Zniszcz ciężki czołg", Tag = "boss" });
            Ready();
            foreach (var p in L.Foes) Spawn(p);
            foreach (var g in Goals) g.Need = Foes.FindAll(f => f.Tag == g.Tag).Count;
            Goals.Add(new Goal { Text = "Dowieź ludzi na okręt", Tag = "", Need = 4 });
            foreach (var p in L.Items) Drop(p.Kind, p.X, p.Z);
            Banner("Desert Impact", "Broń okrętu, startuj!");
        }

        // ---------- pomocnicze ----------
        const float PI = (float)Math.PI;
        float Rnd(float a, float b) { return a + (float)rng.NextDouble() * (b - a); }
        static float Clamp(float v, float a, float b) { return v < a ? a : v > b ? b : v; }
        static float Hyp(float a, float b) { return (float)Math.Sqrt(a * a + b * b); }
        static float Hyp(float a, float b, float c) { return (float)Math.Sqrt(a * a + b * b + c * c); }
        static float Damp(float v, float to, float k, float dt) { return to + (v - to) * (float)Math.Exp(-k * dt); }
        static float Sin(float a) { return (float)Math.Sin(a); }
        static float Cos(float a) { return (float)Math.Cos(a); }
        static float Atan(float a, float b) { return (float)Math.Atan2(a, b); }
        public static float Wrap(float a) { a %= 2 * PI; if (a > PI) a -= 2 * PI; if (a < -PI) a += 2 * PI; return a; }
        public static float Coast(float x) { return 77 + 4 * Sin(x * .06f) + 2.5f * Sin(x * .13f + 1); }
        public static bool Wet(float x, float z) { return z > Coast(x) + 3; }
        public static bool OverShip(float x, float z, float m) { return Math.Abs(x - ShipX) < 29 + m && Math.Abs(z - ShipZ) < 7.5f + m; }
        static bool NearIsland(float x, float z) { return Math.Abs(x - ShipX - 1) < 13 && Math.Abs(z - ShipZ + 5.3f) < 6.5f; }
        void Emit(Fx fx, float x, float y, float z, float size) { Events.Add(new Event { Fx = fx, X = x, Y = y, Z = z, Size = size }); }
        void Banner(string t, string s) { Events.Add(new Event { Fx = Fx.Banner, Text = t, Sub = s }); }
        void Pop(float x, float y, float z, string t) { Events.Add(new Event { Fx = Fx.Text, X = x, Y = y, Z = z, Text = t }); }
        void Earn(int n) { Score = Math.Min(MaxScore, Score + n); }

        public float HillAt(float x, float z, float grow)
        {
            float b = 0;
            foreach (var h in L.Hills)
            {
                float d = Hyp(x - h[0], z - h[1]) - grow;
                if (d < h[2] * 1.3f) b = Math.Max(b, h[3] * Clamp((h[2] * 1.3f - d) / (h[2] * .4f), 0, 1));
            }
            return b;
        }
        float Rise() { float h = Math.Max(HillAt(Me.X, Me.Z, 2.6f), HillAt(Me.X + Me.Vx * .75f, Me.Z + Me.Vz * .75f, 2.6f)); return Math.Max(h * .55f, h - 5.4f); }

        public int Left(Goal g) { return g.Tag == "" ? Math.Max(0, g.Need - Saved) : Foes.FindAll(f => f.Tag == g.Tag).Count; }
        public Goal Next() { return Goals.Find(g => Left(g) > 0); }
        public bool Done { get { return Next() == null; } }

        /// Punkt, do którego prowadzi strzałka
        public bool Target(out float x, out float z)
        {
            x = L.PadX; z = L.PadZ; var g = Next();
            if (g == null || Me.Men >= Craft.Seats) return true;
            float best = 1e9f; bool ok = false;
            if (g.Tag != "")
                foreach (var f in Foes) { if (f.Tag != g.Tag) continue; float d = Hyp(f.X - Me.X, f.Z - Me.Z); if (d < best) { best = d; x = f.X; z = f.Z; ok = true; } }
            else
            {
                foreach (var i in Items) { if (i.Kind != "man") continue; float d = Hyp(i.X - Me.X, i.Z - Me.Z); if (d < best) { best = d; x = i.X; z = i.Z; ok = true; } }
                if (!ok && Me.Men < Left(g))
                    foreach (var f in Foes) { if (f.Men == 0) continue; float d = Hyp(f.X - Me.X, f.Z - Me.Z); if (d < best) { best = d; x = f.X; z = f.Z; ok = true; } }
            }
            return true;
        }

        public string Shortage()
        {
            if (Me.Landed || Me.Dead > 0) return "";
            var l = new List<string>();
            if (Me.Fuel < LowFuel) l.Add("Kończy się paliwo!\nZnajdź paliwo na planszy lub wróć na statek");
            if (Me.Gun < 1) l.Add("Brak amunicji!\nZnajdź amunicję na planszy lub wróć na statek");
            else if (Me.Gun / Craft.Gun < .12f) l.Add("Kończy się amunicja!\nZnajdź amunicję na planszy lub wróć na statek");
            return l.Count == 0 ? "" : l[(int)(Time / 3) % l.Count];
        }

        // ---------- start ----------
        void Ready()
        {
            var m = Me; service = 0; m.X = L.PadX; m.Y = L.PadY; m.Z = L.PadZ; m.Spin = .3f; m.Landed = true; m.Vx = m.Vz = 0; m.Hp = 100;
            m.Gun = Craft.Gun; m.Light = Craft.Light; m.Heavy = Craft.Heavy; m.Fuel = Craft.Tank; m.Flown = false; m.Men = 0;
            m.RocketCd = m.GunCd = m.FlareCd = m.Dead = 0; m.Pitch = m.Roll = 0; m.Yaw = PI * .75f; m.Wreck = false; Lock = null; Hurt = Shake = 0;
        }

        void Spawn(Placement p)
        {
            var k = L.Kinds[p.Kind];
            var f = new Foe { Id = ++ids, K = k, Hp = k.Hp, Tag = p.Kind == "boss" ? "boss" : p.Tag, Men = p.Men, Yaw = Rnd(0, 6.28f), Cd = Rnd(1.5f, Math.Max(1.6f, k.Cooldown)), X = p.X, Z = p.Z };
            if (k.Road)
            {
                for (int tries = 0; tries < 40; tries++)
                {
                    // plansza ma trzy odcinki po 160 m, każdy ze swoimi drogami
                    var e = L.Edges[rng.Next(L.Edges.Count)]; float[] a = L.Nodes[e[0]], b = L.Nodes[e[1]]; float t = Rnd(.1f, .9f);
                    f.X = a[0] + (b[0] - a[0]) * t; f.Z = a[1] + (b[1] - a[1]) * t; f.From = e[0]; f.To = e[1]; f.Yaw = Atan(b[0] - a[0], b[1] - a[1]);
                    if (Math.Abs(f.Z + p.Section * Step) <= Step / 2 && !Foes.Exists(o => Hyp(o.X - f.X, o.Z - f.Z) < 6)) break;
                }
            }
            else if (k.Fixed) { f.Yaw = k.Yaw; Obst.Add(new Obstacle { X = f.X, Z = f.Z, R = k.R + 1 }); }
            f.HomeX = f.Tx = f.X; f.HomeZ = f.Tz = f.Z; Foes.Add(f);
        }

        void Drop(string kind, float x, float z)
        {
            foreach (var o in Obst)
                if (o.Building) { float a = x - o.X, b = z - o.Z, d = Hyp(a, b); if (d < .01f) { a = d = 1; } if (d < 8.5f) { x += a / d * (8.5f - d); z += b / d * (8.5f - d); } }
            Items.Add(new Item { Id = ++ids, Kind = kind, X = x, Z = z, HomeX = x, HomeZ = z });
        }

        // ---------- broń gracza ----------
        void FindAim()
        {
            Foe best = null; float bs = 1e9f;
            if (FreeAim)
            {
                AimX = MouseX; AimZ = MouseZ; AimY = .5f;
                foreach (var f in Foes) { float d = Hyp(f.X - AimX, f.Z - AimZ); if (d < 4.2f && d < bs) { bs = d; best = f; } }
            }
            else
                foreach (var f in Foes)
                {
                    float d = Hyp(f.X - Me.X, f.Z - Me.Z); if (d > 34) continue;
                    float s = d + Math.Abs(Wrap(Atan(f.X - Me.X, f.Z - Me.Z) - Me.Yaw)) * 7 + (f.K.Range > 0 ? 0 : 6) - (f == Lock ? 4 : 0);
                    if (s < bs) { bs = s; best = f; }
                }
            Lock = best;
            if (best != null)
            {
                float t = Hyp(best.X - Me.X, Me.Y, best.Z - Me.Z) / 75; // wyprzedzenie celu
                AimX = best.X + Sin(best.Yaw) * best.Speed * t; AimZ = best.Z + Cos(best.Yaw) * best.Speed * t; AimY = 1;
            }
            else if (!FreeAim) { AimX = Me.X + Sin(Me.Yaw) * 16; AimZ = Me.Z + Cos(Me.Yaw) * 16; AimY = .5f; }
        }

        void Shoot()
        {
            var m = Me;
            if (m.Gun < 1) { m.GunCd = .4f; Emit(Fx.Click, m.X, m.Y, m.Z, 1); return; }
            m.Gun--; if (m.Gun < 1) Banner("Brak amunicji", "");
            float s = Sin(m.Yaw), c = Cos(m.Yaw), ox = 0, oy = Craft.Pivots[7], oz = Craft.Pivots[8];
            if (oz == 0) { m.Side = -m.Side; ox = m.Side * 1.15f; oy = -.45f; oz = 1.5f; } // karabiny po bokach
            float x = m.X + c * ox + s * oz, y = m.Y + oy, z = m.Z - s * ox + c * oz;
            float dx = AimX - x, dy = AimY - y, dz = AimZ - z, l = Hyp(dx, dy, dz); dx += Rnd(-.018f, .018f) * l; dz += Rnd(-.018f, .018f) * l; l = Hyp(dx, dy, dz);
            dx /= l; dy /= l; dz /= l; x += dx * 1.3f; y += dy * 1.3f; z += dz * 1.3f;
            Shots.Add(new Shot { Id = ++ids, Kind = ShotKind.Bullet, X = x, Y = y, Z = z, Vx = dx * 75, Vy = dy * 75, Vz = dz * 75, T = 1.2f, Big = Craft.Big });
            Emit(Fx.Muzzle, x, y, z, Craft.Big ? .6f : .3f); Emit(Fx.Gun, x, y, z, Craft.Big ? 1 : 0);
        }

        public void FireLight()
        {
            var m = Me; if (Phase != Phase.Play || m.Dead > 0 || m.Light < 1 || m.RocketCd > 0) return;
            m.Light--; m.RocketCd = .16f; m.Side = -m.Side; float o = m.Side * 1.55f, x = m.X + Cos(m.Yaw) * o, y = m.Y - .3f, z = m.Z - Sin(m.Yaw) * o;
            float dx = AimX + Rnd(-.5f, .5f) - x, dy = 1 - y, dz = AimZ + Rnd(-.5f, .5f) - z, l = Hyp(dx, dy, dz);
            Shots.Add(new Shot { Id = ++ids, Kind = ShotKind.Light, X = x, Y = y, Z = z, Vx = dx / l * 52, Vy = dy / l * 52, Vz = dz / l * 52, T = 1.6f });
            Emit(Fx.Rocket, x, y, z, 1);
        }

        public void FireHeavy()
        {
            var m = Me; if (Phase != Phase.Play || m.Dead > 0 || m.Heavy < 1 || m.RocketCd > 0) return;
            m.Heavy--; m.RocketCd = .22f; m.Side = -m.Side; float s = Sin(m.Yaw), c = Cos(m.Yaw), o = m.Side * (Craft.Id == "ah64" ? 2.45f : Craft.Id == "cobra" ? 2.07f : 1.5f);
            Shots.Add(new Shot { Id = ++ids, Kind = ShotKind.Heavy, X = m.X + c * o, Y = m.Y - .4f, Z = m.Z - s * o, Vx = s * 16, Vy = -1, Vz = c * 16, T = 4, Speed = 18, Target = Lock, Ax = AimX, Az = AimZ });
            Emit(Fx.Rocket, m.X, m.Y, m.Z, 1.4f);
        }

        public void DropFlares()
        {
            var m = Me; if (Phase != Phase.Play || m.Dead > 0 || m.FlareCd > 0) return; m.FlareCd = 7; int first = Flares.Count;
            for (int i = 0; i < 8; i++) { float a = i / 8f * PI * 2; Flares.Add(new Flare { Id = ++ids, X = m.X, Y = m.Y - .5f, Z = m.Z, Vx = Cos(a) * 9 + m.Vx * .4f, Vy = 3, Vz = Sin(a) * 9 + m.Vz * .4f, T = 2.2f }); }
            foreach (var s in Shots) if (s.Kind == ShotKind.FoeMissile) s.Lure = Flares[first + rng.Next(8)];
            Emit(Fx.Ping, m.X, m.Y, m.Z, 2);
        }

        // ---------- obrażenia ----------
        public void Damage(Foe f, float n)
        {
            if (f.Dead) return;
            if (Craft.Weak && f.K.Id == "boss") { if (Time > shieldT) { shieldT = Time + 1.5f; Pop(f.X, 3, f.Z, "Za gruby pancerz"); } return; }
            f.Hp -= n; f.Hit = .08f; if (f.Hp > 0) return;
            f.Dead = true; Foes.Remove(f); Wrecks.Add(f); if (Lock == f) Lock = null;
            combo = comboT > 0 ? Math.Min(combo + 1, 2) : 1; comboT = 4;
            float depth = new[] { .8f, 1.05f, 1.3f }[(int)Clamp((float)Math.Round(-f.Z / Step), 0, 2)];
            int got = (int)Math.Round(f.K.Points * (f.K.Id == "camp" ? 1 : combo) * depth / 10) * 10; Earn(got); Kills++; Pop(f.X, 3, f.Z, "+" + got);
            if (f.K.Id == "camp") { f.Freed = true; Emit(Fx.Explosion, f.X + 3.2f, 2.6f, f.Z - .7f, .7f); for (int i = 0; i < f.Men; i++) Drop("man", f.X + 4 + i % 2 * 3.4f, f.Z + 4 + (i >> 1) * 3.4f); Banner("Jeńcy wolni", "Zawieź ich na okręt"); Emit(Fx.Good, f.X, 0, f.Z, 1); return; }
            bool big = f.K.Id == "tanker" || f.K.Id == "boss" || f.K.Fixed && f.K.Id != "aa" && f.K.Id != "flak";
            Emit(Fx.Explosion, f.X, 1.2f, f.Z, big ? 2.1f : 1.3f); Emit(Fx.Mark, f.X, 0, f.Z, big ? 4 : 2.6f);
            if (f.K.Fixed && big) Emit(Fx.Explosion, f.X + 1.5f, 2, f.Z - 1, 1.3f);
            Shake = Math.Max(Shake, big ? .6f : .3f);
            var g = Goals.Find(o => o.Tag != "" && o.Tag == f.Tag);
            if (g != null && Left(g) == 0) { Earn(500); Banner("Cel wykonany", g.Text); Emit(Fx.Good, f.X, 0, f.Z, 1); if (Done) Banner("Wszystkie cele wykonane", "Wracaj na okręt"); }
            for (int i = 0; i < f.Men; i++) Drop("man", f.X + (i % 2 == 1 ? 2 : -2), f.Z + 5 + i / 2 * 3.2f);
            if (f.K.Id == "tanker" || f.K.Boom) Blast(f.X, f.Z, 7, 20);
            if (Wet(f.X, f.Z)) return;
            if (f.K.Id == "truck") { Drop(new[] { "fuel", "ammo", "armor" }[rng.Next(3)], f.X + 2.6f, f.Z + 2.6f); if (rng.NextDouble() < .15) Drop("ammo", f.X - 2.6f, f.Z + 2.6f); }
            if (f.K.Id == "tanker") Drop("fuel", f.X + 2.8f, f.Z + 2.8f);
        }

        void Blast(float x, float z, float r, float n) { foreach (var f in Foes.ToArray()) { float d = Hyp(f.X - x, f.Z - z) - f.K.R; if (d < r) Damage(f, n * (1 - Math.Max(0, d) / r * .6f)); } }

        void Wound(float n)
        {
            if (Me.Dead > 0 || Phase != Phase.Play) return; n *= FoeDamage * Craft.Hurt; Me.Hp -= n; Hurt = Math.Min(1, .35f + n / 30); Shake = Math.Max(Shake, Math.Min(.8f, n / 28));
            if (Me.Hp > 0) return; Me.Hp = 0; Me.Dead = .01f; Emit(Fx.Explosion, Me.X, Me.Y, Me.Z, 1); Banner("Trafiony!", "");
        }

        // ---------- krok gry ----------
        public void Update(float dt)
        {
            Time += dt; comboT -= dt; Hurt = Math.Max(0, Hurt - dt * 1.8f); Shake = Math.Max(0, Shake - dt * 2.4f);
            if (Phase != Phase.Play) return;
            Fly(dt); if (Phase != Phase.Play) return;
            Hoist(dt);
            foreach (var f in Foes.ToArray()) if (!f.Dead) Drive(f, dt);
            for (int i = Flares.Count - 1; i >= 0; i--) { var q = Flares[i]; q.T -= dt; q.Vy -= 6 * dt; q.X += q.Vx * dt; q.Y = Math.Max(.2f, q.Y + q.Vy * dt); q.Z += q.Vz * dt; if (q.T <= 0) Flares.RemoveAt(i); }
            ShotsStep(dt);
            if (ShipHp <= 0 && Phase == Phase.Play) { Phase = Phase.Lost; Banner("Okręt zniszczony", ""); }
        }

        void Fly(float dt)
        {
            var m = Me; var c = Craft; float ix = InX, iy = InY, l = Hyp(ix, iy); if (l > 1) { ix /= l; iy /= l; }
            if (m.Dead > 0) { ix = iy = 0; }
            float floor = OverShip(m.X, m.Z, 1) ? Deck + 1.1f : 1.1f, lift = m.Spin < .9f ? 0 : Clamp(.12f + (m.Y - floor) / 2.6f, 0, 1); m.Spin = Math.Min(1, m.Spin + .5f * dt);
            float ax = (ix - iy) * .7071f * c.Speed * lift, az = (-ix - iy) * .7071f * c.Speed * lift, ox = m.Vx, oz = m.Vz;
            if (m.Dead <= 0) { m.Vx = Damp(m.Vx, ax, 2.3f, dt); m.Vz = Damp(m.Vz, az, 2.3f, dt); }
            m.X += m.Vx * dt; m.Z += m.Vz * dt;
            if (Math.Abs(m.X) > LimX) { m.X = Clamp(m.X, -LimX, LimX); m.Vx = 0; }
            if (m.Z < MinZ || m.Z > MaxZ) { m.Z = Clamp(m.Z, MinZ, MaxZ); m.Vz = 0; }
            float spd = Hyp(m.Vx, m.Vz);
            if (m.Dead <= 0)
            {
                FindAim(); float want = m.Yaw;
                if (FreeAim) want = Atan(AimX - m.X, AimZ - m.Z); else if (Lock != null && Fire) want = Atan(Lock.X - m.X, Lock.Z - m.Z); else if (Hyp(ax, az) > 3) want = Atan(ax, az);
                if (m.Landed && m.Y < floor + .6f) want = m.Yaw;
                m.Yaw += Clamp(Wrap(want - m.Yaw) * 5, -c.Turn, c.Turn) * dt;
                bool near = Hyp(m.X - L.PadX, m.Z - L.PadZ) < 5, pad = near && ix == 0 && iy == 0 && !Fire && spd < 4 || m.Spin < .9f;
                if (pad && near) { m.X = Damp(m.X, L.PadX, 1.2f, dt); m.Z = Damp(m.Z, L.PadZ, 1.2f, dt); }
                m.Landed = pad; if (m.Y > 8) m.Flown = true;
                bool isl = NearIsland(m.X, m.Z); float up = pad ? 0 : Rise(), wy = pad ? L.PadY : isl ? 16 : (OverShip(m.X, m.Z, 3) ? 11 : 9) + up;
                m.Y = Damp(m.Y, wy, pad ? 1.5f : isl || up > 0 && wy > m.Y ? 3.4f : 1.7f, dt);
                if (pad && near && m.Y < L.PadY + 1.5f) Refill(dt); else service = 0;
                if (Phase != Phase.Play) return;
                if (!pad)
                {
                    float was = m.Fuel; m.Fuel -= dt * c.Burn; if (was >= LowFuel && m.Fuel < LowFuel) Emit(Fx.Click, m.X, m.Y, m.Z, 2);
                    if (m.Fuel <= 0) { m.Fuel = 0; Wound(9999); Banner("Brak paliwa", "Śmigłowiec spada"); }
                }
                m.RocketCd -= dt; m.GunCd -= dt; m.FlareCd = Math.Max(0, m.FlareCd - dt);
                if (Fire && m.GunCd <= 0) { m.GunCd = c.Rate; Shoot(); }
                m.GunYaw = Clamp(Wrap(Atan(AimX - m.X, AimZ - m.Z) - m.Yaw), -1.6f, 1.6f); m.GunPitch = Atan(m.Y - AimY, Math.Max(4, Hyp(AimX - m.X, AimZ - m.Z))) * .8f;
            }
            else
            {
                m.Dead += dt; m.Yaw += 7 * dt; float gy = 1 + HillAt(m.X, m.Z, 0); if (!m.Wreck) { m.Y -= (2 + m.Dead * 7) * dt; if (rng.NextDouble() < dt * 40) Emit(Fx.Smoke, m.X, m.Y, m.Z, 1); }
                if (m.Y < gy && !m.Wreck) { m.Wreck = true; m.Y = gy; m.Vx = m.Vz = 0; Emit(Fx.Explosion, m.X, gy, m.Z, 2.4f); if (gy < 1.5f) Emit(Fx.Mark, m.X, 0, m.Z, 4); }
                if (m.Dead > 3.2f)
                {
                    if (--Lives > 0)
                    {
                        float x = Clamp(m.X, 10 - LimX, LimX - 10), z = Wet(x, m.Z) ? Coast(x) - 6 : m.Z + 3; int men = m.Men;
                        for (int i = 0; i < men; i++) Drop("man", x + i * 3 - men * 1.5f, z);
                        Shots.Clear(); Ready(); m.Flown = true; Banner("Nowy śmigłowiec", "Pozostałe życia: " + Lives);
                    }
                    else { Phase = Phase.Lost; return; }
                }
            }
            float s = Sin(m.Yaw), k = Cos(m.Yaw), acx = (m.Vx - ox) / dt * .5f + m.Vx, acz = (m.Vz - oz) / dt * .5f + m.Vz;
            m.Pitch = Damp(m.Pitch, Clamp((acx * s + acz * k) * .018f, -.38f, .38f), 5, dt); m.Roll = Damp(m.Roll, Clamp(-(acx * k - acz * s) * .02f, -.42f, .42f), 5, dt);
            if (m.Hp < 35 && m.Dead <= 0 && rng.NextDouble() < dt * 14) Emit(Fx.Smoke, m.X - s, m.Y + 1, m.Z - k, .6f);
            if (m.Y < 7.8f && !OverShip(m.X, m.Z, 1) && !m.Wreck && rng.NextDouble() < dt * 26) { float a = Rnd(0, 6.28f); Emit(Wet(m.X, m.Z) ? Fx.Splash : Fx.Dust, m.X + Cos(a) * 3, .3f, m.Z + Sin(a) * 3, 1); }
        }

        void Refill(float dt)
        {
            var m = Me; var c = Craft; m.Hp = Math.Min(100, m.Hp + 13 * dt); m.Heavy = Math.Min(c.Heavy, m.Heavy + c.Heavy * .22f * dt); m.Light = Math.Min(c.Light, m.Light + c.Light * .22f * dt);
            m.Fuel = Math.Min(c.Tank, m.Fuel + c.Tank * .22f * dt); m.Gun = Math.Min(c.Gun, m.Gun + c.Gun * .22f * dt);
            if (m.Men > 0) { Saved += m.Men; Earn(m.Men * 1000); Pop(m.X, m.Y + 2, m.Z, "Uratowani: " + m.Men + ", +" + m.Men * 1000); m.Men = 0; Emit(Fx.Good, m.X, m.Y, m.Z, 1); }
            bool full = m.Hp > 99.5f && m.Light > c.Light - .05f && m.Heavy > c.Heavy - .05f && m.Fuel > c.Tank - .5f && m.Gun > c.Gun - 1;
            if (m.Flown || !full) service += dt; else service = 0;
            if (!full || m.Flown && service < 1.6f || !m.Flown) return;
            service = 0; m.Flown = false; m.Light = c.Light; m.Heavy = c.Heavy; m.Gun = c.Gun;
            if (Done) { Earn(1000 + Lives * 500); Phase = Phase.Won; Emit(Fx.Good, m.X, m.Y, m.Z, 1); } else Phase = Phase.Pick;
        }

        /// Wybór śmigłowca na okręcie
        public void Choose(string id)
        {
            if (Phase != Phase.Pick) return; var c = L.Crafts.Find(q => q.Id == id); if (c != null && c != Craft) { Craft = c; float hp = Me.Hp, y = Me.Yaw; Ready(); Me.Spin = 1; Me.Hp = hp; Me.Yaw = y; }
            Phase = Phase.Play;
        }

        void Hoist(float dt)
        {
            var m = Me; float spd = Hyp(m.Vx, m.Vz);
            if (Winch != null && m.Dead > 0) { var i = Winch; i.X = Clamp(i.X, 6 - LimX, LimX - 6); if (Wet(i.X, i.Z)) i.Z = Coast(i.X) - 6; i.W = 0; Winch = null; }
            if (Winch == null && m.Dead <= 0 && !m.Landed && spd < 8)
            {
                float bd = 4.4f; foreach (var i in Items) { float d = Hyp(i.X - m.X, i.Z - m.Z); if (d < bd && !(i.Kind == "man" && m.Men >= Craft.Seats)) { bd = d; Winch = i; } }
                if (Winch != null) Emit(Fx.Ping, m.X, m.Y, m.Z, 1);
            }
            foreach (var i in Items) if (i != Winch) i.Y = Math.Max(0, i.Y - 14 * dt);
            if (Winch == null) return;
            var w = Winch; w.W += dt / Reel; float f = 5 + w.W * 12; w.X = Damp(w.X, m.X, f, dt); w.Z = Damp(w.Z, m.Z, f, dt); w.Y = Math.Max(0, (m.Y - 2.4f) * (float)Math.Pow(Math.Min(1, w.W), .8));
            if (w.W < 1) return;
            Items.Remove(w); Winch = null; string t = "";
            if (w.Kind == "fuel") { m.Fuel = Math.Min(Craft.Tank, m.Fuel + 35); t = "Paliwo"; }
            if (w.Kind == "ammo") { m.Gun = Math.Min(Craft.Gun, m.Gun + (float)Math.Round(Craft.Gun * .45)); m.Light = Math.Min(Craft.Light, m.Light + (float)Math.Ceiling(Craft.Light / 2f)); m.Heavy = Math.Min(Craft.Heavy, m.Heavy + (float)Math.Ceiling(Craft.Heavy / 2f)); t = "Amunicja"; }
            if (w.Kind == "armor") { m.Hp = Math.Min(100, m.Hp + 35); t = "Pancerz"; }
            if (w.Kind == "man") { m.Men++; t = "Na pokładzie " + m.Men + "/" + Craft.Seats; }
            Pop(m.X, m.Y + 2, m.Z, t); Emit(Fx.Good, m.X, m.Y, m.Z, 1);
        }

        // ---------- wróg ----------
        void Drive(Foe f, float dt)
        {
            var k = f.K; f.Hit = Math.Max(0, f.Hit - dt);
            if (k.Id == "shore")
            {
                f.Cd -= dt; if (f.Cd > 0) return; f.Cd = Rnd(7, 10);
                Shots.Add(new Shot { Id = ++ids, Kind = ShotKind.ShoreMissile, X = f.X, Y = 3.4f, Z = f.Z, Vx = Rnd(-2, 2), Vy = 12, Vz = 9, T = 14, Damage = Rnd(0, 1) < .55f ? 1 : 0, Ax = ShipX + Rnd(-20, 20), StartZ = f.Z });
                Emit(Fx.Smoke, f.X, 1.5f, f.Z - 2.5f, 1.4f); Emit(Fx.Rocket, f.X, 2, f.Z, .6f); return;
            }
            if (k.Spin) f.TopYaw += dt * 1.3f;
            if (!k.Fixed)
            {
                if (k.Road)
                {
                    float[] n = L.Nodes[f.To], p = L.Nodes[f.From]; float l = Math.Max(.01f, Hyp(n[0] - p[0], n[1] - p[1])); f.Tx = n[0] - (n[1] - p[1]) / l * 1.1f; f.Tz = n[1] + (n[0] - p[0]) / l * 1.1f;
                    if (Hyp(f.X - n[0], f.Z - n[1]) < 3.2f) { var o = roads[f.To].FindAll(i => i != f.From); int nx = o.Count > 0 ? o[rng.Next(o.Count)] : f.From; f.From = f.To; f.To = nx; }
                }
                else if (f.Stop > 0) f.Stop -= dt;
                else if (Hyp(f.X - f.Tx, f.Z - f.Tz) < 3 || (f.Nav -= dt) < 0) { f.Nav = 12; f.Stop = Rnd(.5f, 3); float a = Rnd(0, 6.28f); f.Tx = Clamp(f.HomeX + Cos(a) * 9, 6 - LimX, LimX - 6); f.Tz = Clamp(f.HomeZ + Sin(a) * 9, MinZ + 4, 68); }
                float da = Wrap(Atan(f.Tx - f.X, f.Tz - f.Z) - f.Yaw), go = f.Stop > 0 ? 0 : k.Speed * Math.Max(.25f, Cos(da));
                f.Speed = Damp(f.Speed, go, 2.5f, dt); if (f.Stop <= 0) f.Yaw += Clamp(da, -1, 1) * (k.Road ? 3.4f : 1.5f) * dt;
                f.X += Sin(f.Yaw) * f.Speed * dt; f.Z += Cos(f.Yaw) * f.Speed * dt;
                if (!k.Road) foreach (var o in Obst) { float d = Hyp(f.X - o.X, f.Z - o.Z), q = o.R + 1.5f; if (d < q && d > .01f) { f.X += (f.X - o.X) / d * (q - d); f.Z += (f.Z - o.Z) / d * (q - d); } }
                foreach (var o in Foes) { if (o == f) continue; float dx = f.X - o.X, dz = f.Z - o.Z, d = Hyp(dx, dz), q = k.R + o.K.R + .3f; if (d < q && d > .01f) { f.X += dx / d * (q - d) * dt * 3; f.Z += dz / d * (q - d) * dt * 3; } }
                if (f.Speed > 2 && Hyp(f.X - Me.X, f.Z - Me.Z) < 60 && rng.NextDouble() < dt * f.Speed * .6f) Emit(Fx.Dust, f.X - Sin(f.Yaw) * 2.2f, .3f, f.Z - Cos(f.Yaw) * 2.2f, .7f);
            }
            if (k.Range <= 0) return;
            {
                float dx = Me.X - f.X, dz = Me.Z - f.Z, d = Hyp(dx, dz), ta = Wrap(Atan(dx, dz) - f.Yaw - f.TopYaw); bool seen = Foes.Exists(o => o.K.Id == "radar"); float rng2 = k.Range * (seen ? 1.15f : .95f);
                if (d < rng2 + 8) f.TopYaw += Clamp(ta * 4, -2.4f, 2.4f) * dt;
                if (Me.Dead > 0 || Me.Landed && OverShip(Me.X, Me.Z, 0) || d > rng2) return;
                f.Cd -= dt / FoeCooldown * (seen ? 1.25f : 1) * (1 + Clamp(-f.Z / Step, 0, 3) * .05f); if (f.Cd > 0 || Math.Abs(ta) > .25f) return;
                if (k.Fire == "mg") { FoeShot(f, ShotKind.FoeBullet, 27, 3, 2); f.Burst = (f.Burst + 1) % 4; f.Cd = f.Burst > 0 ? .13f : Math.Max(.8f, k.Cooldown); Emit(Fx.FoeGun, f.X, 2, f.Z, 1); }
                else if (k.Fire == "shell") { FoeShot(f, ShotKind.FoeShell, 36, 13, 1.2f); f.Cd = k.Cooldown; Emit(Fx.Shell, f.X, 2.2f, f.Z, 1); Emit(Fx.Smoke, f.X + Sin(f.Yaw + f.TopYaw) * 3.5f, 2.2f, f.Z + Cos(f.Yaw + f.TopYaw) * 3.5f, .7f); }
                else { FoeShot(f, ShotKind.FoeMissile, 12, 22, 0); f.Cd = Math.Max(3.5f, k.Cooldown); Emit(Fx.Rocket, f.X, 2, f.Z, 1); }
            }
        }

        void FoeShot(Foe f, ShotKind kind, float sp, float dmg, float jit)
        {
            const float y = 2.2f; float dx = Me.X - f.X, dz = Me.Z - f.Z, t = Hyp(dx, dz, Me.Y - y) / sp * .95f, x = dx + Me.Vx * t + Rnd(-jit, jit), z = dz + Me.Vz * t + Rnd(-jit, jit), h = Me.Y - y, l = Hyp(x, h, z);
            Shots.Add(new Shot { Id = ++ids, Kind = kind, X = f.X + x / l * 2.4f, Y = y + h / l * 1.5f, Z = f.Z + z / l * 2.4f, Vx = x / l * sp, Vy = h / l * sp, Vz = z / l * sp, T = kind == ShotKind.FoeMissile ? 6.5f : 3, Damage = dmg, Speed = 15 });
        }

        static void Steer(Shot s, float x, float y, float z, float rate, float sp, float dt)
        {
            float ax = x - s.X, ay = y - s.Y, az = z - s.Z, l = Math.Max(.001f, Hyp(ax, ay, az)), v = Math.Max(.001f, Hyp(s.Vx, s.Vy, s.Vz)), k = 1 - (float)Math.Exp(-rate * dt);
            float vx = s.Vx / v, vy = s.Vy / v, vz = s.Vz / v; vx += (ax / l - vx) * k; vy += (ay / l - vy) * k; vz += (az / l - vz) * k; v = Math.Max(.001f, Hyp(vx, vy, vz)); s.Vx = vx / v * sp; s.Vy = vy / v * sp; s.Vz = vz / v * sp;
        }

        void ShotsStep(float dt)
        {
            MissileWarning = false;
            for (int i = Shots.Count - 1; i >= 0; i--)
            {
                if (i >= Shots.Count) continue; var s = Shots[i]; s.T -= dt; bool dead = s.T < 0;
                if (s.Kind == ShotKind.Heavy) { s.Speed = Math.Min(46, s.Speed + 42 * dt); if (s.Target != null && !s.Target.Dead) { s.Ax = s.Target.X; s.Az = s.Target.Z; } Steer(s, s.Ax, .8f, s.Az, 5, s.Speed, dt); }
                if (s.Kind == ShotKind.FoeMissile)
                {
                    if (s.Lure != null) { if (s.Lure.T > 0) { Steer(s, s.Lure.X, s.Lure.Y, s.Lure.Z, 1.9f, s.Speed, dt); if (Hyp(s.X - s.Lure.X, s.Y - s.Lure.Y, s.Z - s.Lure.Z) < 1.5f) dead = true; } }
                    else { Steer(s, Me.X, Me.Y, Me.Z, 1.9f, s.Speed, dt); if (Me.Dead <= 0) MissileWarning = true; }
                }
                if (s.Kind == ShotKind.ShoreMissile)
                {
                    float far = (s.Z - s.StartZ) / (ShipZ - s.StartZ); Steer(s, s.Ax, far < .55f ? 15 : 3, ShipZ - 6, 1.7f, 17, dt);
                    if (s.Damage > 0 && s.Z > ShipZ - 26) { Emit(Fx.Explosion, s.X, s.Y, s.Z, .7f); Shots.RemoveAt(i); continue; } // działka okrętu zestrzeliły rakietę
                    if (s.Z > ShipZ - 8 && s.Y < 8) { Emit(Fx.Explosion, s.X, s.Y, s.Z, 1.5f); float was = ShipHp; ShipHp = Math.Max(0, ShipHp - 6); if (was >= 40 && ShipHp < 40) Banner("Okręt płonie", "Zniszcz wyrzutnie na plaży"); Shots.RemoveAt(i); continue; }
                }
                s.X += s.Vx * dt; s.Y += s.Vy * dt; s.Z += s.Vz * dt;
                if (s.Kind <= ShotKind.Heavy)
                {
                    Foe hit = null; foreach (var f in Foes) if (s.Y < 2.4f && Hyp(f.X - s.X, f.Z - s.Z) < f.K.R + .25f) { hit = f; break; }
                    if (hit != null) { dead = true; if (s.Kind == ShotKind.Bullet) { Damage(hit, Craft.Damage * (hit.K.Fixed && hit.K.Id != "aa" && hit.K.Id != "flak" && hit.K.Id != "shore" ? 1.3f : 1)); Emit(Fx.Spark, s.X, s.Y, s.Z, s.Big ? 1 : .6f); } }
                    if (s.Y < .15f) { dead = true; if (s.Kind == ShotKind.Bullet) Emit(Wet(s.X, s.Z) ? Fx.Splash : Fx.Dust, s.X, .2f, s.Z, .5f); }
                    if (dead && s.Big) Blast(s.X, s.Z, 1.5f, .632f);
                    if (dead && s.Kind != ShotKind.Bullet) { bool h = s.Kind == ShotKind.Light; Emit(Fx.Explosion, s.X, Math.Max(.5f, s.Y), s.Z, h ? .5f : 1); Emit(Fx.Mark, s.X, 0, s.Z, h ? 1.2f : 1.9f); Blast(s.X, s.Z, h ? 2.6f : 3.6f, h ? 7 : 22); }
                }
                else if (s.Kind != ShotKind.ShoreMissile)
                {
                    if (Me.Dead <= 0 && Hyp(s.X - Me.X, s.Y - Me.Y, s.Z - Me.Z) < (s.Kind == ShotKind.FoeBullet ? 1.5f : 1.9f)) { dead = true; Emit(Fx.Spark, s.X, s.Y, s.Z, s.Kind == ShotKind.FoeBullet ? .7f : 2); Wound(s.Damage); }
                    else if (s.Y < 0) dead = true;
                    if (dead && s.Kind == ShotKind.FoeMissile) Emit(Fx.Explosion, s.X, Math.Max(.3f, s.Y), s.Z, .6f);
                }
                if (dead) Shots.Remove(s);
            }
            warnT -= dt; if (MissileWarning && warnT <= 0) { warnT = .22f; Emit(Fx.Ping, Me.X, Me.Y, Me.Z, 1); }
        }
    }
}
