using System.Collections.Generic;
using System.IO;
using System.Text;
using UnityEngine;
using UnityEngine.Rendering;

namespace HeliAttack.View
{
    /// Modele przeniesione z gry w przeglądarce (Resources/models.bytes). Oś z jest już odbita na potrzeby Unity.
    public static class Models
    {
        static Dictionary<string, Mesh> all;
        public static Material Lit, Char, Water, Smoke, Fire, Decal, Rope;

        public static void Load()
        {
            if (all != null) return;
            all = new Dictionary<string, Mesh>();
            using (var r = new BinaryReader(new MemoryStream(Resources.Load<TextAsset>("models").bytes)))
            {
                int n = r.ReadInt32();
                for (int k = 0; k < n; k++)
                {
                    string name = Encoding.ASCII.GetString(r.ReadBytes(r.ReadByte())); int vc = r.ReadInt32(), ic = r.ReadInt32();
                    var v = new Vector3[vc]; var q = new Vector3[vc]; var c = new Color32[vc]; var t = new int[ic];
                    for (int i = 0; i < vc; i++)
                    {
                        v[i] = new Vector3(r.ReadSingle(), r.ReadSingle(), r.ReadSingle()); q[i] = new Vector3(r.ReadSingle(), r.ReadSingle(), r.ReadSingle());
                        c[i] = new Color32(r.ReadByte(), r.ReadByte(), r.ReadByte(), r.ReadByte());
                    }
                    for (int i = 0; i < ic; i++) t[i] = r.ReadInt32();
                    var m = new Mesh { name = name, indexFormat = vc > 65000 ? IndexFormat.UInt32 : IndexFormat.UInt16 };
                    m.vertices = v; m.normals = q; m.colors32 = c; m.triangles = t; m.RecalculateBounds(); m.UploadMeshData(true); all[name] = m;
                }
            }
            var lit = Resources.Load<Shader>("Shaders/VertexLit"); var part = Resources.Load<Shader>("Shaders/Particle");
            Lit = new Material(lit); Char = new Material(lit); Char.SetColor("_Tint", new Color(.16f, .12f, .1f));
            Water = new Material(Resources.Load<Shader>("Shaders/Water"));
            var soft = Soft();
            Smoke = Mat(part, soft, false); Fire = Mat(part, soft, true); Decal = Mat(part, soft, false); Rope = Mat(part, Texture2D.whiteTexture, false);
            Decal.renderQueue = 2900;
        }

        static Material Mat(Shader s, Texture t, bool add)
        {
            var m = new Material(s); m.SetTexture("_MainTex", t); m.SetFloat("_Src", (float)BlendMode.SrcAlpha); m.SetFloat("_Dst", (float)(add ? BlendMode.One : BlendMode.OneMinusSrcAlpha)); return m;
        }

        static Texture2D Soft()
        {
            const int n = 64; var t = new Texture2D(n, n, TextureFormat.RGBA32, true); var p = new Color32[n * n];
            for (int y = 0; y < n; y++)
                for (int x = 0; x < n; x++)
                {
                    float dx = (x + .5f) / n * 2 - 1, dy = (y + .5f) / n * 2 - 1, d = Mathf.Sqrt(dx * dx + dy * dy), a = Mathf.Clamp01(1 - d); a = a * a * (3 - 2 * a);
                    a *= .75f + .25f * Mathf.PerlinNoise(x * .11f, y * .11f); p[y * n + x] = new Color32(255, 255, 255, (byte)(a * 255));
                }
            t.SetPixels32(p); t.wrapMode = TextureWrapMode.Clamp; t.Apply(true, true); return t;
        }

        public static bool Has(string name) { return all.ContainsKey(name); }

        public static GameObject Make(string name, Transform parent, Material mat = null)
        {
            var g = new GameObject(name); if (parent) g.transform.SetParent(parent, false);
            if (all.TryGetValue(name, out var m)) { g.AddComponent<MeshFilter>().sharedMesh = m; g.AddComponent<MeshRenderer>().sharedMaterial = mat ? mat : Lit; }
            return g;
        }

        // przeliczenie z układu zasad gry na układ Unity
        public static Vector3 Pos(float x, float y, float z) { return new Vector3(x, y, -z); }
        public static Quaternion RotX(float a) { return Quaternion.AngleAxis(-a * Mathf.Rad2Deg, Vector3.right); }
        public static Quaternion RotY(float a) { return Quaternion.AngleAxis(-a * Mathf.Rad2Deg, Vector3.up); }
        public static Quaternion RotZ(float a) { return Quaternion.AngleAxis(a * Mathf.Rad2Deg, Vector3.forward); }
    }
}
