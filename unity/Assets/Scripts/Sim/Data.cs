using System;
using System.Collections.Generic;
using System.Globalization;

// Zasady gry bez żadnych odwołań do Unity, żeby dało się je testować osobno (katalog testy/).
// Układ współrzędnych: x w prawo, y w górę, z w stronę morza. Lustrzane odbicie osi z robi dopiero warstwa Unity.
namespace HeliAttack.Sim
{
    public class Craft
    {
        public string Id, Name;
        public float Tank, Speed, Turn, Burn, Hurt, Rate, Damage, Hum;
        public int Gun, Light, Heavy, Seats;
        public bool Big, Weak;
        public float[] Pivots; // wirnik, śmigło ogonowe i działko: po trzy współrzędne
    }

    public class Kind
    {
        public string Id, Name, Fire;
        public bool Fixed, Road, Boom, Spin;
        public float Hp, Speed, R, Range, Cooldown, Scale, TopX, TopY, TopZ, Yaw;
        public int Points;
    }

    public class Obstacle { public float X, Z, R; public bool Building; }
    public class Placement { public string Kind, Tag; public float X, Z; public int Men, Section; }

    public class Level
    {
        public readonly List<Craft> Crafts = new List<Craft>();
        public readonly Dictionary<string, Kind> Kinds = new Dictionary<string, Kind>();
        public readonly List<Placement> Foes = new List<Placement>(), Items = new List<Placement>();
        public readonly List<float[]> Nodes = new List<float[]>(), Hills = new List<float[]>();
        public readonly List<int[]> Edges = new List<int[]>();
        public readonly List<Obstacle> Obstacles = new List<Obstacle>();
        public float PadX, PadY, PadZ;

        static float F(string s) { return float.Parse(s, CultureInfo.InvariantCulture); }
        static int I(string s) { return (int)F(s); }

        public static Level Parse(string text)
        {
            var l = new Level();
            foreach (var raw in text.Split('\n'))
            {
                var p = raw.Trim().Split(' ');
                switch (p[0])
                {
                    case "craft":
                        var c = new Craft
                        {
                            Id = p[1], Name = p[2].Replace('_', ' '), Tank = F(p[3]), Speed = F(p[4]), Turn = F(p[5]), Burn = F(p[6]), Hurt = F(p[7]),
                            Gun = I(p[8]), Light = I(p[9]), Heavy = I(p[10]), Seats = I(p[11]), Rate = F(p[12]), Damage = F(p[13]),
                            Big = p[14] == "1", Weak = p[15] == "1", Hum = F(p[16]), Pivots = new float[9]
                        };
                        for (int i = 0; i < 9; i++) c.Pivots[i] = F(p[17 + i]);
                        l.Crafts.Add(c);
                        break;
                    case "kind":
                        l.Kinds[p[1]] = new Kind
                        {
                            Id = p[1], Name = p[2].Replace('_', ' '), Fixed = p[3] == "1", Road = p[4] == "1", Hp = F(p[5]), Speed = F(p[6]), R = F(p[7]),
                            Points = I(p[8]), Range = F(p[9]), Cooldown = F(p[10]), Fire = p[11], Boom = p[12] == "1", Spin = p[13] == "1", Scale = F(p[14]),
                            TopX = F(p[15]), TopY = F(p[16]), TopZ = F(p[17]), Yaw = F(p[18])
                        };
                        break;
                    case "foe":
                        l.Foes.Add(new Placement { Kind = p[1], X = F(p[2]), Z = F(p[3]), Tag = p[4] == "-" ? "" : p[4], Men = I(p[5]), Section = I(p[6]) });
                        break;
                    case "item": l.Items.Add(new Placement { Kind = p[1], X = F(p[2]), Z = F(p[3]) }); break;
                    case "node": l.Nodes.Add(new[] { F(p[1]), F(p[2]) }); break;
                    case "edge": l.Edges.Add(new[] { I(p[1]), I(p[2]) }); break;
                    case "obst": l.Obstacles.Add(new Obstacle { X = F(p[1]), Z = F(p[2]), R = F(p[3]), Building = p[4] == "1" }); break;
                    case "hill": l.Hills.Add(new[] { F(p[1]), F(p[2]), F(p[3]), F(p[4]) }); break;
                    case "pad": l.PadX = F(p[1]); l.PadY = F(p[2]); l.PadZ = F(p[3]); break;
                }
            }
            return l;
        }
    }
}
