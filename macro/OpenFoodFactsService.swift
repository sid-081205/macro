import Foundation

struct OpenFoodFactsService {
    static func fetchProduct(barcode: String) async throws -> FoodProduct {
        let urlString = "https://world.openfoodfacts.org/api/v2/product/\(barcode).json"

        guard let url = URL(string: urlString) else {
            throw OpenFoodFactsError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw OpenFoodFactsError.productNotFound
        }

        // Debug: Print raw response
        if let jsonString = String(data: data, encoding: .utf8) {
            print("📦 API Response for barcode \(barcode):")
            print(jsonString.prefix(2000)) // Print first 2000 chars
        }

        let decoder = JSONDecoder()
        // Don't use automatic key decoding - we'll handle it manually

        do {
            let apiResponse = try decoder.decode(OpenFoodFactsResponse.self, from: data)

            guard apiResponse.status == 1, let product = apiResponse.product else {
                throw OpenFoodFactsError.productNotFound
            }

            // Debug: Print extracted nutrition values
            print("✅ Product found: \(product.displayName)")
            print("📊 Nutrition per 100g:")
            print("  Calories: \(product.nutriments.caloriesPer100g)")
            print("  Protein: \(product.nutriments.proteinPer100g)g")
            print("  Carbs: \(product.nutriments.carbsPer100g)g")
            print("  Fat: \(product.nutriments.fatPer100g)g")

            return product
        } catch {
            print("❌ Decoding error: \(error)")
            throw OpenFoodFactsError.decodingError
        }
    }
}

enum OpenFoodFactsError: LocalizedError {
    case invalidURL
    case productNotFound
    case networkError
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "invalid barcode"
        case .productNotFound:
            return "product not found in database"
        case .networkError:
            return "network error occurred"
        case .decodingError:
            return "failed to decode product data"
        }
    }
}

struct OpenFoodFactsResponse: Codable {
    let status: Int
    let product: FoodProduct?
}

struct FoodProduct: Codable {
    let productName: String?
    let brands: String?
    let nutriments: Nutriments

    var displayName: String {
        if let name = productName, !name.isEmpty {
            return name
        } else if let brand = brands, !brand.isEmpty {
            return brand
        } else {
            return "unknown product"
        }
    }
}

struct Nutriments: Codable {
    // Per 100g values (most reliable)
    let energyKcal100g: Double?
    let proteins100g: Double?
    let carbohydrates100g: Double?
    let fat100g: Double?

    // Base values (might be per 100g or per serving)
    let energyKcal: Double?
    let proteins: Double?
    let carbohydrates: Double?
    let fat: Double?

    // Alternative naming
    let energy100g: Double?

    enum CodingKeys: String, CodingKey {
        // Per 100g values
        case energyKcal100g = "energy-kcal_100g"
        case proteins100g = "proteins_100g"
        case carbohydrates100g = "carbohydrates_100g"
        case fat100g = "fat_100g"

        // Base values
        case energyKcal = "energy-kcal"
        case proteins
        case carbohydrates
        case fat

        // Alternative
        case energy100g = "energy_100g"
    }

    // Return per-100g values with multiple fallbacks
    var caloriesPer100g: Double {
        // Try _100g first (most explicit)
        if let kcal = energyKcal100g {
            return kcal
        }
        // Try energy_100g and convert from kJ to kcal if needed
        if let energy = energy100g {
            // If it's in kJ (> 1000), convert to kcal
            return energy > 1000 ? energy / 4.184 : energy
        }
        // Fall back to base value
        if let kcal = energyKcal {
            return kcal
        }
        print("⚠️ No calorie data found")
        return 0
    }

    var proteinPer100g: Double {
        if let protein = proteins100g {
            return protein
        }
        if let protein = proteins {
            return protein
        }
        print("⚠️ No protein data found")
        return 0
    }

    var carbsPer100g: Double {
        if let carbs = carbohydrates100g {
            return carbs
        }
        if let carbs = carbohydrates {
            return carbs
        }
        print("⚠️ No carbs data found")
        return 0
    }

    var fatPer100g: Double {
        if let fatValue = fat100g {
            return fatValue
        }
        if let fatValue = fat {
            return fatValue
        }
        print("⚠️ No fat data found")
        return 0
    }
}
