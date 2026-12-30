using System;
using System.IO;
using System.Linq;
using HeliAttack.Sim;

// Automat gra próbną misję bez grafiki: dotnet run --project unity/testy [śmigłowiec]
class Program
{
    static void Main(string[] a)
    {
        var dir = AppContext.BaseDirectory; while (!Directory.Exists(Path.Combine(dir, "Assets"))) dir = Path.GetDirectoryName(dir.TrimEnd('/', '\\'));
        var level = Level.Parse(File.ReadAllText(Path.Combine(dir, "Assets/Resources/desert.txt")));
        Console.WriteLine($"śmigłowce {level.Crafts.Count}, wrogowie {level.Foes.Count}, drogi {level.Edges.Count}, wzgórza {level.Hills.Count}");
        foreach (var c in level.Crafts) if (a.Length == 0 || a.Contains(c.Id)) for (int seed = 1; seed <= 4; seed++) Play(level, c.Id, seed);
    }

    static void Play(Level level, string craft, int seed)
    {
        var g = new Game(level, craft, seed); const float dt = 1 / 60f; float minZ = 0; int i = 0, picks = 0; bool home = false;
        for (; i < 60 * 1500 && g.Phase != Phase.Won && g.Phase != Phase.Lost; i++)
        {
            var m = g.Me; g.Events.Clear(); if (g.Phase == Phase.Pick) { picks++; g.Choose(craft); }
            float dist = Dist(m.X - level.PadX, m.Z - level.PadZ);
            if (m.Fuel < 25 + dist / 22 * 1.1f || m.Hp < 30 || m.Gun < 5) home = true; if (m.Landed && m.Fuel > g.Craft.Tank - 1 && m.Hp > 99) home = false;
            float tx, tz; g.Target(out tx, out tz); if (home || g.Done) { tx = level.PadX; tz = level.PadZ; }
            else { var it = g.Items.Where(q => Dist(q.X - m.X, q.Z - m.Z) < 30 && (q.Kind != "man" || m.Men < g.Craft.Seats) && (q.Kind != "fuel" || m.Fuel < g.Craft.Tank * .8f) && (q.Kind != "armor" || m.Hp < 80)).OrderBy(q => Dist(q.X - m.X, q.Z - m.Z)).FirstOrDefault(); if (it != null) { tx = it.X; tz = it.Z; } }
            float dx = tx - m.X, dz = tz - m.Z, d = Dist(dx, dz); bool toFoe = !home && !g.Done && g.Foes.Any(f => f.X == tx && f.Z == tz);
            float stop = toFoe ? 18 : home || g.Done ? 1.5f : 1, k = d < stop ? 0 : Math.Min(1, d / 14); if (d < .001f) d = 1;
            float wx = dx / d * k, wz = dz / d * k; g.InX = (wx - wz) * .7071f; g.InY = (-wx - wz) * .7071f; // odwrotność przeliczenia ze sterowania
            g.Fire = g.Lock != null && !m.Landed; if (g.Lock != null && i % 40 == 0) { g.FireLight(); g.FireHeavy(); } if (g.MissileWarning) g.DropFlares();
            g.Update(dt); minZ = Math.Min(minZ, m.Z);
            if (float.IsNaN(m.X + m.Y + m.Z + m.Yaw)) throw new Exception("NaN");
        }
        Console.WriteLine($"{craft,-6} {g.Phase,-5} {i / 60,5} s  punkty {g.Score,6}  życia {g.Lives}  uratowani {g.Saved}  okręt {g.ShipHp,3}  dokąd {minZ:0}  lądowania {picks}  zostało: {string.Join(", ", g.Goals.Where(q => g.Left(q) > 0).Select(q => q.Text + " " + g.Left(q)))}");
    }
    static float Dist(float a, float b) { return (float)Math.Sqrt(a * a + b * b); }
}
