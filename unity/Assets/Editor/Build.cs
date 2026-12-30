using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.SceneManagement;
using UnityEngine;

namespace HeliAttack.Editor
{
    public static class Build
    {
        const string ScenePath = "Assets/Scenes/Main.unity";

        [MenuItem("Heli Attack/Zbuduj APK")]
        public static void Android()
        {
            Settings(); Directory.CreateDirectory("Assets/Scenes");
            if (!File.Exists(ScenePath)) { var s = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single); EditorSceneManager.SaveScene(s, ScenePath); }
            Directory.CreateDirectory("build/Android");
            var r = BuildPipeline.BuildPlayer(new[] { new EditorBuildSettingsScene(ScenePath, true) }, "build/Android/heli-attack-2.apk", BuildTarget.Android, BuildOptions.None);
            Debug.Log("Heli Attack 2: " + r.summary.result + ", " + r.summary.totalSize / 1048576 + " MB");
            if (Application.isBatchMode) EditorApplication.Exit(r.summary.result == UnityEditor.Build.Reporting.BuildResult.Succeeded ? 0 : 1);
        }

        static void Settings()
        {
            PlayerSettings.productName = "Heli Attack 2"; PlayerSettings.companyName = "SG-Tech"; PlayerSettings.bundleVersion = "0.1"; PlayerSettings.Android.bundleVersionCode = 1;
            PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.Android, "pl.sajmon.heliattack2"); PlayerSettings.colorSpace = ColorSpace.Linear;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.AutoRotation; PlayerSettings.allowedAutorotateToPortrait = PlayerSettings.allowedAutorotateToPortraitUpsideDown = false; PlayerSettings.allowedAutorotateToLandscapeLeft = PlayerSettings.allowedAutorotateToLandscapeRight = true;
            PlayerSettings.SetScriptingBackend(NamedBuildTarget.Android, ScriptingImplementation.IL2CPP); PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64; PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
            PlayerSettings.SetManagedStrippingLevel(NamedBuildTarget.Android, ManagedStrippingLevel.Low); EditorUserBuildSettings.buildAppBundle = false;
            var icon = AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/Icon/icon.png"); if (icon) PlayerSettings.SetIcons(NamedBuildTarget.Unknown, new[] { icon }, IconKind.Any);
        }
    }
}
