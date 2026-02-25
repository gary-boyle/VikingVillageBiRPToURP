using UnityEngine;
using UnityEngine.Rendering;

// Attach this script to any GameObject you want outlined
[RequireComponent(typeof(Renderer))]
public class SimpleOutline : MonoBehaviour
{
    public Color outlineColor = Color.black;
    public float outlineThickness = 0.03f;
    private CommandBuffer cb;
    private Material outlineMat;
    private Renderer rend;
    private Camera cam;

    void OnEnable()
    {
        outlineMat = new Material(Shader.Find("Custom/Outline"));
        outlineMat.SetColor("_OutlineColor", outlineColor);
        outlineMat.SetFloat("_OutlineThickness", outlineThickness);

        rend = GetComponent<Renderer>();
        cam = Camera.main; // Or assign differently, as needed
        cb = new CommandBuffer();
        cb.name = "Simple Outline Pass";
        cb.DrawRenderer(rend, outlineMat);
        cam.AddCommandBuffer(CameraEvent.AfterForwardOpaque, cb);
    }

    void OnDisable()
    {
        if (cam != null && cb != null)
            cam.RemoveCommandBuffer(CameraEvent.AfterForwardOpaque, cb);
    }
}