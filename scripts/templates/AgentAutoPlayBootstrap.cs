#if UNITY_EDITOR
using System;
using UnityEditor;
using UnityEngine;

/// <summary>
/// Env-gated bootstrap for headless agent runs (the container side of the visual
/// feedback loop). When AGENT_AUTOCAPTURE=1 is set in the editor's environment, the
/// editor opens the project scene, enters play mode after a delay, attaches the
/// CaptureTool frame recorder, and stops recording after a fixed duration. With the
/// env var unset (every human machine) this script is inert.
///
/// Env vars:
///   AGENT_AUTOCAPTURE               = 1 to enable
///   AGENT_AUTOCAPTURE_START_DELAY_S = seconds after load before Play (default 8)
///   AGENT_AUTOCAPTURE_DURATION_S    = seconds of play to record (default 12)
/// </summary>
public static class AgentAutoPlayBootstrap
{
    static double tStart;
    static bool armed;
    static bool played;
    static bool recording;
    static float startDelay;
    static float duration;

    [InitializeOnLoadMethod]
    static void Boot()
    {
        if (Environment.GetEnvironmentVariable("AGENT_AUTOCAPTURE") != "1") return;
        if (armed) return;
        armed = true;
        startDelay = float.Parse(Environment.GetEnvironmentVariable("AGENT_AUTOCAPTURE_START_DELAY_S") ?? "8");
        duration = float.Parse(Environment.GetEnvironmentVariable("AGENT_AUTOCAPTURE_DURATION_S") ?? "12");
        tStart = EditorApplication.timeSinceStartup;
        EditorApplication.delayCall += () =>
        {
            string scene = Environment.GetEnvironmentVariable("AGENT_OPEN_SCENE");
            if (string.IsNullOrEmpty(scene))
            {
                var guids = AssetDatabase.FindAssets("t:Scene", new[] { "Assets/Scenes" });
                if (guids.Length > 0) scene = AssetDatabase.GUIDToAssetPath(guids[0]);
            }
            // Entering play mode reloads the domain (Enter Play Mode Options default),
            // which re-fires Boot; never try to (re)open a scene while playing.
            if (!string.IsNullOrEmpty(scene) && !EditorApplication.isPlaying) EditorApplication.OpenScene(scene);
            played = EditorApplication.isPlaying;
            tStart = EditorApplication.timeSinceStartup;
            EditorApplication.update += OnUpdate;
            Debug.Log($"[AgentAutoBoot] armed: play at +{startDelay}s, record {duration}s");
        };
    }

    static void OnUpdate()
    {
        double t = EditorApplication.timeSinceStartup - tStart;
        if (!played && t >= startDelay)
        {
            played = true;
            EditorApplication.ExecuteMenuItem("Edit/Play");
            Debug.Log("[AgentAutoBoot] entered play mode");
        }
        if (played && !recording && EditorApplication.isPlaying)
        {
            recording = true;
            CaptureTool.ToggleRecording();
            Debug.Log("[AgentAutoBoot] recording started");
        }
        if (recording && EditorApplication.isPlaying && t >= startDelay + duration)
        {
            recording = false;
            played = false;
            CaptureTool.ToggleRecording(); // stop recording
            EditorApplication.ExecuteMenuItem("Edit/Play"); // leave play mode
            EditorApplication.update -= OnUpdate;
            Debug.Log("[AgentAutoBoot] session complete");
        }
    }
}
#endif