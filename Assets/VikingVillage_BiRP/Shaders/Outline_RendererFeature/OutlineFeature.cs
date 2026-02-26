using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using System.Collections.Generic;

public class OutlineRendererFeature : ScriptableRendererFeature
{
    [System.Serializable]
    public class Settings
    {
        public Material outlineMaterial;
        public LayerMask outlineLayer = 0;
        public RenderPassEvent passEvent = RenderPassEvent.AfterRenderingOpaques;
    }

    public Settings settings = new Settings();
    OutlinePass outlinePass;

    public override void Create()
    {
        if (settings.outlineMaterial == null)
        {
            Debug.LogError("Assign an outline Material to the OutlineRendererFeature in the inspector");
            return;
        }
        outlinePass = new OutlinePass(settings);
        outlinePass.renderPassEvent = settings.passEvent;
    }

    public override void AddRenderPasses(ScriptableRenderer renderer, ref RenderingData renderingData)
    {
        if (settings.outlineMaterial != null)
            renderer.EnqueuePass(outlinePass);
    }

    class OutlinePass : ScriptableRenderPass
    {
        Settings settings;
        List<Renderer> outlineRenderers = new List<Renderer>();

        public OutlinePass(Settings settings)
        {
            this.settings = settings;
        }

        // Find all renderers on the outline layer for *this* camera
        void FindOutlineRenderers()
        {
            outlineRenderers.Clear();
            foreach (var obj in GameObject.FindGameObjectsWithTag("OutlineSelectable"))  // see "Adding outlines" below for details
            {
                var rend = obj.GetComponent<Renderer>();
                if (rend != null && ((1 << obj.layer) & settings.outlineLayer) != 0)
                    outlineRenderers.Add(rend);
            }
        }

        public override void Execute(ScriptableRenderContext context, ref RenderingData renderingData)
        {
            // Find objects to outline each frame (can optimize with dirty flags etc if needed)
            FindOutlineRenderers();

            var cmd = CommandBufferPool.Get("URP Outline Pass");

            foreach (var rend in outlineRenderers)
            {
                // Optionally: If you want per-object color, set a MaterialPropertyBlock here
                cmd.DrawRenderer(rend, settings.outlineMaterial);
            }

            context.ExecuteCommandBuffer(cmd);
            CommandBufferPool.Release(cmd);
        }
    }
}
