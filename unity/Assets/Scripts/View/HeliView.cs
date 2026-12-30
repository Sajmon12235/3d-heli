using HeliAttack.Sim;
using UnityEngine;

namespace HeliAttack.View
{
    /// Model śmigłowca z obracającymi się częściami
    public class HeliView
    {
        public readonly Transform Root; readonly Transform tilt, rotor, tail, gun; float spin;

        public HeliView(Craft c, Transform parent)
        {
            Root = new GameObject(c.Name).transform; if (parent) Root.SetParent(parent, false);
            tilt = new GameObject("tilt").transform; tilt.SetParent(Root, false);
            Models.Make("h_" + c.Id, tilt);
            rotor = Part(c, "_r", 0); tail = Part(c, "_t", 3); gun = Part(c, "_g", 6);
        }

        Transform Part(Craft c, string s, int i)
        {
            if (!Models.Has("h_" + c.Id + s)) return null;
            var t = Models.Make("h_" + c.Id + s, tilt).transform; t.localPosition = Models.Pos(c.Pivots[i], c.Pivots[i + 1], c.Pivots[i + 2]); return t;
        }

        public void Spin(float speed, float dt)
        {
            spin += speed * dt; if (rotor) rotor.localRotation = Models.RotY(spin * 31); if (tail) tail.localRotation = Models.RotX(spin * 40);
        }

        public void Set(Player m, float time)
        {
            float bob = m.Landed ? 0 : Mathf.Sin(time * 2) * .12f; Root.localPosition = Models.Pos(m.X, m.Y + bob, m.Z); Root.localRotation = Models.RotY(m.Yaw);
            tilt.localRotation = Models.RotX(m.Pitch) * Models.RotZ(m.Roll); if (gun) gun.localRotation = Models.RotX(m.GunPitch) * Models.RotY(m.GunYaw);
        }
    }
}
