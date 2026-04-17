using UnityEngine;
using TMPro; // Це дозволяє скрипту бачити компоненти TextMeshPro

#if UNITY_EDITOR
using UnityEditor;
#endif

public class Domino : MonoBehaviour
{
    [Header("Значення кісточки")]
    [Range(0, 6)] public int topValue = 0; // Повзунок від 0 до 6
    [Range(0, 6)] public int bottomValue = 0;

    [Header("Посилання на текст")]
    public TextMeshPro topTextDisplay;
    public TextMeshPro bottomTextDisplay;

    [Header("Контейнери для точок")]
    public Transform topDotsContainer;     // Батько для верхніх точок
    public Transform bottomDotsContainer;  // Батько для нижніх точок

    [Header("Префаб точки")]
    public GameObject dotPrefab;  // Префаб сфери для точки

    private Vector3 dotScale = new Vector3(0.15f, 0.05f, 0.15f);  // Масштаб точки (як в префабі)

    // Цей метод автоматично оновлює текст і точки на моделі, 
    // як тільки ти змінюєш цифру в Інспекторі Unity
    void OnValidate()
    {
        // Оновлюємо текст
        if (topTextDisplay != null) 
            topTextDisplay.text = topValue.ToString();
            
        if (bottomTextDisplay != null) 
            bottomTextDisplay.text = bottomValue.ToString();

        // Оновлюємо точки
        UpdateDots();
    }

    /// <summary>
    /// Оновлює позиції точок на основі topValue та bottomValue
    /// </summary>
    void UpdateDots()
    {
        if (topDotsContainer != null)
            SpawnDots(topDotsContainer, topValue);

        if (bottomDotsContainer != null)
            SpawnDots(bottomDotsContainer, bottomValue);
    }

    /// <summary>
    /// Створює точки в контейнері на основі значення
    /// </summary>
    /// <param name="container">Контейнер (батько) для точок</param>
    /// <param name="value">Значення (0-6)</param>
    void SpawnDots(Transform container, int value)
    {
        // Очищаємо старі точки
        foreach (Transform child in container)
        {
#if UNITY_EDITOR
            DestroyImmediate(child.gameObject);
#else
            Destroy(child.gameObject);
#endif
        }

        // Отримуємо позиції для цього значення
        Vector3[] positions = DotPositions.GetDotPositions(value);

        // Створюємо нові точки
        foreach (Vector3 position in positions)
        {
            GameObject dot = CreateDot(container, position);
        }
    }

    /// <summary>
    /// Створює одну точку
    /// </summary>
    GameObject CreateDot(Transform parent, Vector3 localPosition)
    {
        GameObject dot;

        // Якщо є префаб, клонуємо його, інакше створюємо сферу
        if (dotPrefab != null)
        {
#if UNITY_EDITOR
            dot = (GameObject)PrefabUtility.InstantiatePrefab(dotPrefab, parent);
#else
            dot = Instantiate(dotPrefab, parent);
#endif
        }
        else
        {
            dot = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            dot.name = "Dot";
            
            // Видаляємо колайдер сфери якщо він не потрібен
            Collider collider = dot.GetComponent<Collider>();
            if (collider != null)
#if UNITY_EDITOR
                DestroyImmediate(collider);
#else
                Destroy(collider);
#endif

            dot.transform.SetParent(parent, false);
            dot.GetComponent<Renderer>().material.color = Color.white;
        }

        // Встановлюємо позицію та масштаб
        dot.transform.localPosition = localPosition;
        dot.transform.localScale = dotScale;

        return dot;
    }
}