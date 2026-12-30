using System.Collections.Generic;
using UnityEngine;

namespace HeliAttack.View
{
    /// Wybuchy, dym, kurz, iskry, błyski światła i ślady na ziemi
    public class Effects
    {
        readonly ParticleSystem fire, smoke, spark; readonly List<Light> lights = new List<Light>(); readonly List<float> left = new List<float>();
        readonly List<Transform> marks = new List<Transform>(); int mark, light;

        public Effects(Transform root)
        {
            smoke = Make(root, "smoke", Models.Smoke, 900, false); fire = Make(root, "fire", Models.Fire, 700, false); spark = Make(root, "spark", Models.Fire, 500, true);
            for (int i = 0; i < 3; i++)
            {
                var l = new GameObject("flash").AddComponent<Light>(); l.transform.SetParent(root, false); l.type = LightType.Point; l.color = new Color(1, .62f, .28f); l.range = 24; l.intensity = 0; l.shadows = LightShadows.None; l.enabled = false; lights.Add(l); left.Add(0);
            }
            var quad = new Mesh { name = "mark" };
            quad.vertices = new[] { new Vector3(-1, 0, -1), new Vector3(-1, 0, 1), new Vector3(1, 0, 1), new Vector3(1, 0, -1) }; quad.uv = new[] { Vector2.zero, Vector2.up, Vector2.one, Vector2.right };
            var c = new Color32(48, 28, 20, 200); quad.colors32 = new[] { c, c, c, c }; quad.triangles = new[] { 0, 1, 2, 0, 2, 3 }; quad.RecalculateBounds();
            for (int i = 0; i < 48; i++)
            {
                var g = new GameObject("mark"); g.transform.SetParent(root, false); g.AddComponent<MeshFilter>().sharedMesh = quad; var r = g.AddComponent<MeshRenderer>(); r.sharedMaterial = Models.Decal; r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off; g.SetActive(false); marks.Add(g.transform);
            }
        }

        static ParticleSystem Make(Transform root, string name, Material mat, int max, bool stretch)
        {
            var g = new GameObject(name); g.transform.SetParent(root, false); var p = g.AddComponent<ParticleSystem>(); p.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
            var m = p.main; m.simulationSpace = ParticleSystemSimulationSpace.World; m.maxParticles = max; m.playOnAwake = false; m.loop = true; m.startSpeed = 0; if (stretch) m.gravityModifier = 1.2f;
            var e = p.emission; e.enabled = false; var s = p.shape; s.enabled = false;
            var size = p.sizeOverLifetime; size.enabled = true; size.size = new ParticleSystem.MinMaxCurve(1, stretch ? AnimationCurve.Linear(0, 1, 1, .2f) : AnimationCurve.EaseInOut(0, .55f, 1, 1.6f));
            var col = p.colorOverLifetime; col.enabled = true; var gr = new Gradient();
            gr.SetKeys(new[] { new GradientColorKey(Color.white, 0), new GradientColorKey(Color.white, 1) }, new[] { new GradientAlphaKey(1, 0), new GradientAlphaKey(.75f, .4f), new GradientAlphaKey(0, 1) }); col.color = gr;
            var r = g.GetComponent<ParticleSystemRenderer>(); r.sharedMaterial = mat; r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off; r.receiveShadows = false; r.maxParticleSize = 3;
            if (stretch) { r.renderMode = ParticleSystemRenderMode.Stretch; r.lengthScale = 1; r.velocityScale = .06f; }
            p.Play(); return p;
        }

        static void Emit(ParticleSystem p, Vector3 at, Vector3 v, float size, float life, Color32 c)
        {
            var e = new ParticleSystem.EmitParams { position = at, velocity = v, startSize = size, startLifetime = life, startColor = c }; if (p.main.gravityModifier.constant == 0) e.rotation = Random.Range(0f, 360f); p.Emit(e, 1);
        }

        public void Explosion(Vector3 at, float k)
        {
            int n = Mathf.RoundToInt(10 + 10 * k);
            for (int i = 0; i < n; i++) { var d = Random.onUnitSphere; d.y = Mathf.Abs(d.y); Emit(fire, at + d * k * .5f, d * Random.Range(1.5f, 6f) * k, Random.Range(1.4f, 3.2f) * k, Random.Range(.25f, .6f), new Color32(255, (byte)Random.Range(110, 210), 60, 255)); }
            for (int i = 0; i < n * .8f; i++) { var d = Random.insideUnitSphere; byte g = (byte)Random.Range(40, 90); Emit(smoke, at + d * k, new Vector3(d.x * 2.5f, Random.Range(1.5f, 5f), d.z * 2.5f) * Mathf.Sqrt(k), Random.Range(2f, 4f) * k, Random.Range(.9f, 2.2f), new Color32(g, (byte)(g * .92f), (byte)(g * .88f), 190)); }
            for (int i = 0; i < n; i++) { var d = Random.onUnitSphere; d.y = Mathf.Abs(d.y) + .3f; Emit(spark, at, d * Random.Range(6f, 17f) * Mathf.Sqrt(k), Random.Range(.18f, .38f), Random.Range(.4f, .9f), new Color32(255, 210, 120, 255)); }
            var l = lights[light]; l.transform.localPosition = at + Vector3.up * 3; l.range = 16 + 10 * k; left[light] = 1; l.enabled = true; light = (light + 1) % lights.Count;
        }
        public void Smoke(Vector3 at, float k) { byte g = (byte)Random.Range(60, 130); Emit(smoke, at, new Vector3(Random.Range(-.6f, .6f), Random.Range(1f, 2.4f), Random.Range(-.6f, .6f)), Random.Range(1.1f, 2f) * k, Random.Range(.7f, 1.4f), new Color32(g, g, g, 170)); }
        public void Trail(Vector3 at, float k) { Emit(smoke, at, new Vector3(0, .3f, 0), .8f * k, .8f, new Color32(225, 215, 205, 130)); Emit(fire, at, Vector3.zero, .7f * k, .09f, new Color32(255, 180, 90, 255)); }
        public void Dust(Vector3 at, float k) { Emit(smoke, at, new Vector3(Random.Range(-1.5f, 1.5f), Random.Range(.5f, 1.6f), Random.Range(-1.5f, 1.5f)), Random.Range(1f, 2f) * k, Random.Range(.5f, 1.1f), new Color32(226, 178, 122, 110)); }
        public void Splash(Vector3 at, float k) { Emit(smoke, at, new Vector3(Random.Range(-1.5f, 1.5f), Random.Range(.8f, 2f), Random.Range(-1.5f, 1.5f)), Random.Range(.8f, 1.6f) * k, Random.Range(.4f, .8f), new Color32(225, 245, 245, 130)); }
        public void Sparks(Vector3 at, float k) { for (int i = 0; i < 4 * k + 2; i++) { var d = Random.onUnitSphere; d.y = Mathf.Abs(d.y) + .2f; Emit(spark, at, d * Random.Range(3f, 9f), .22f, Random.Range(.15f, .35f), new Color32(255, 215, 130, 255)); } }
        public void Muzzle(Vector3 at, float k) { Emit(fire, at, Vector3.zero, 2.4f * k, .06f, new Color32(255, 214, 130, 255)); }

        public void Mark(Vector3 at, float k)
        {
            var t = marks[mark]; mark = (mark + 1) % marks.Count; t.gameObject.SetActive(true); t.localPosition = new Vector3(at.x, .09f + mark * .0012f, at.z); t.localScale = Vector3.one * k * 1.25f; t.localRotation = Quaternion.Euler(0, Random.Range(0, 360), 0);
        }

        public void Update(float dt)
        {
            for (int i = 0; i < lights.Count; i++) { if (left[i] <= 0) continue; left[i] -= dt * 3.2f; if (left[i] <= 0) lights[i].enabled = false; else lights[i].intensity = left[i] * left[i] * 3.5f; }
        }
        public void Clear() { smoke.Clear(); fire.Clear(); spark.Clear(); foreach (var m in marks) m.gameObject.SetActive(false); foreach (var l in lights) l.enabled = false; }
    }
}
