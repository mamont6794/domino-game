using UnityEngine;

/// <summary>
/// Визначає розташування точок на половинці кісточки доміно для кожного значення (0-6)
/// </summary>
public static class DotPositions
{
    // Стандартні позиції для точок на половинці доміно (як на справжніх костях)
    // Координати: x (ліво-право), z (вверх-вниз) на площині половинки
    private static readonly Vector3[] POSITIONS = new Vector3[]
    {
        // Позиція 0: не використовується (0 точок)
        Vector3.zero,
        
        // Позиція 1: центр (1 точка)
        Vector3.zero,
        
        // Позиція 2: верхній лівий кут (2 точки)
        new Vector3(-0.3f, 0, 0.3f),
        
        // Позиція 3: верхній правий кут (для 2 точок)
        new Vector3(0.3f, 0, 0.3f),
        
        // Позиція 4: нижній лівий кут (3 точки)
        new Vector3(-0.3f, 0, -0.3f),
        
        // Позиція 5: нижній правий кут (4+ точки)
        new Vector3(0.3f, 0, -0.3f),
        
        // Позиція 6: центр лівий (для 5-6 точок)
        new Vector3(-0.3f, 0, 0),
        
        // Позиція 7: центр правий (для 6 точок)
        new Vector3(0.3f, 0, 0),
        
        // Позиція 8: центр верхній (для 3 точок)
        new Vector3(0, 0, 0.15f),
        
        // Позиція 9: центр нижній (для 3 точок)
        new Vector3(0, 0, -0.15f),
    };

    /// <summary>
    /// Повертає масив позицій для відповідного значення (0-6)
    /// </summary>
    /// <param name="value">Значення половинки (0-6)</param>
    /// <returns>Масив Vector3 позицій точок</returns>
    public static Vector3[] GetDotPositions(int value)
    {
        return value switch
        {
            0 => new Vector3[] { },  // Без точок
            
            1 => new Vector3[]       // 1 точка в центрі
            {
                POSITIONS[1],  // Center
            },
            
            2 => new Vector3[]       // 2 точки - діагональ
            {
                POSITIONS[2],  // Top-left
                POSITIONS[5],  // Bottom-right
            },
            
            3 => new Vector3[]       // 3 точки - діагональ
            {
                POSITIONS[2],  // Top-left
                POSITIONS[1],  // Center
                POSITIONS[5],  // Bottom-right
            },
            
            4 => new Vector3[]       // 4 точки - кути
            {
                POSITIONS[2],  // Top-left
                POSITIONS[3],  // Top-right
                POSITIONS[4],  // Bottom-left
                POSITIONS[5],  // Bottom-right
            },
            
            5 => new Vector3[]       // 5 точок - кути + центр
            {
                POSITIONS[2],  // Top-left
                POSITIONS[3],  // Top-right
                POSITIONS[1],  // Center
                POSITIONS[4],  // Bottom-left
                POSITIONS[5],  // Bottom-right
            },
            
            6 => new Vector3[]       // 6 точок - два стовпці
            {
                POSITIONS[2],  // Top-left
                POSITIONS[6],  // Center-left
                POSITIONS[4],  // Bottom-left
                POSITIONS[3],  // Top-right
                POSITIONS[7],  // Center-right
                POSITIONS[5],  // Bottom-right
            },
            
            _ => new Vector3[] { }  // За замовчуванням None
        };
    }

    /// <summary>
    /// Повертає кількість точок для значення
    /// </summary>
    public static int GetDotCount(int value)
    {
        return value switch
        {
            0 => 0,
            1 => 1,
            2 => 2,
            3 => 3,
            4 => 4,
            5 => 5,
            6 => 6,
            _ => 0
        };
    }
}
