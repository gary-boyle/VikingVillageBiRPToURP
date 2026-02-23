using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class SetTargetFrameRate : MonoBehaviour
{
    public int target;
    // Start is called before the first frame update
    void Start()
    {
        Application.targetFrameRate = target;
    }
}
