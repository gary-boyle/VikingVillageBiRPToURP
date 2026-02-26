using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.Rendering.RenderGraphModule;

using System.Collections.Generic;

public class OutlineRendererFeature_RenderGraph : ScriptableRendererFeature
{
    [System.Serializable]
    public class Settings
    {
        public Material outlineMaterial;
        public LayerMask outlineLayer = 0;
        public RenderPassEvent passEvent = RenderPassEvent.AfterRenderingOpaques;
    }
    public Settings settings = new Settings();

    OutlinePass_RenderGraph outlinePass;

    public override void Create()
    {
        if (settings.outlineMaterial == null)
        {
            Debug.LogError("Assign an outline Material to the OutlineRendererFeature in the inspector");
            return;
        }
        outlinePass = new OutlinePass_RenderGraph(settings);
        outlinePass.renderPassEvent = settings.passEvent;
    }

    public override void AddRenderPasses(ScriptableRenderer renderer, ref RenderingData renderingData)
    {
        if (settings.outlineMaterial != null)
            renderer.EnqueuePass(outlinePass);
    }

    class OutlinePass_RenderGraph : ScriptableRenderPass
    {
        private Settings settings;

        public OutlinePass_RenderGraph(Settings settings)
        {
            this.settings = settings;
        }

        // ------------- RENDER GRAPH ADAPTATION ---------------

        // 1. PASS DATA struct to store what is needed
        class PassData
        {
            public List<Renderer> outlineRenderers;
            public Material outlineMaterial;
        }

        // 2. Your render logic goes here as static method
        static void ExecutePass(PassData data, RasterGraphContext context)
        {
            if (data.outlineRenderers == null || data.outlineMaterial == null)
                return;

            foreach (var rend in data.outlineRenderers)
            {
                context.cmd.DrawRenderer(rend, data.outlineMaterial);
            }
        }

        // 3. Implement RecordRenderGraph (required)
        public override void RecordRenderGraph(RenderGraph renderGraph, ContextContainer frameContext)
        {
            var passName = "Outline Render Pass";

            // Add a render pass to the Render Graph
            using (var builder = renderGraph.AddRasterRenderPass<PassData>(passName, out var passData))
            {
                // Find the renderers you want to outline
                passData.outlineRenderers = FindOutlineRenderers();
                passData.outlineMaterial = settings.outlineMaterial;

                // Bind the camera's active color texture as the rendering target (required)
                var frameData = frameContext.Get<UniversalResourceData>();
                builder.SetRenderAttachment(frameData.activeColorTexture, 0);

                // Outlines can read from active color if you want (e.g., for blit)
                // builder.UseTexture(frameData.activeColorTexture);

                // Bind the pass logic
                builder.SetRenderFunc(static (PassData pd, RasterGraphContext ctx) => ExecutePass(pd, ctx));
            }
        }

        // 4. Find outline renderers (can be optimized)
        List<Renderer> FindOutlineRenderers()
        {
            var result = new List<Renderer>();
            foreach (var obj in GameObject.FindGameObjectsWithTag("OutlineSelectable"))
            {
                var rend = obj.GetComponent<Renderer>();
                if (rend != null && ((1 << obj.layer) & settings.outlineLayer) != 0)
                    result.Add(rend);
            }
            
            return result;
        }
    }
}