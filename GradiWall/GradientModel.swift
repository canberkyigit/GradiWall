//
//  GradientModel.swift
//  GradiWall
//
//  Created by Canberk Yigit on 22.07.2025.
//

import SwiftUI
import Foundation

struct GradientColor: Codable, Equatable {
    var hex: String
    var opacity: Double
    
    init(hex: String, opacity: Double = 1.0) {
        self.hex = hex
        self.opacity = opacity
    }
    
    var color: Color {
        Color(hex: hex).opacity(opacity)
    }
    
    var rgb: (r: Int, g: Int, b: Int) {
        let color = Color(hex: hex)
        let components = color.cgColor?.components ?? [0, 0, 0]
        return (
            r: Int(components[0] * 255),
            g: Int(components[1] * 255),
            b: Int(components[2] * 255)
        )
    }
    
    func withRGB(r: Int, g: Int, b: Int) -> GradientColor {
        let hex = String(format: "#%02X%02X%02X", r, g, b)
        return GradientColor(hex: hex, opacity: self.opacity)
    }
}

struct Gradient: Codable, Equatable {
    var type: String // "linear", "radial", "conic", "angular", "mesh"
    var colors: [GradientColor]
    var angle: Double
    var name: String?
    var intensity: Double // 0.0 to 1.0 for animation intensity
    
    init(type: String = "linear", colors: [GradientColor], angle: Double = 45, name: String? = nil, intensity: Double = 1.0) {
        self.type = type
        self.colors = colors
        self.angle = angle
        self.name = name
        self.intensity = intensity
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

class GradientManager: ObservableObject {
    @Published var currentGradient: Gradient
    @Published var favorites: [Gradient] = []
    @Published var isOpacityMode: Bool = true
    @Published var isAnimating: Bool = false
    @Published var selectedPreset: String = "modern"
    
    private let userDefaults = UserDefaults.standard
    private let modernColorPalettes = [
        ["#667eea", "#764ba2", "#f093fb"],
        ["#4facfe", "#00f2fe", "#43e97b"],
        ["#fa709a", "#fee140", "#ff9a9e"],
        ["#a8edea", "#fed6e3", "#ffecd2"],
        ["#ff9a9e", "#fecfef", "#fecfef"],
        ["#ffecd2", "#fcb69f", "#ff9a9e"],
        ["#a8edea", "#fed6e3", "#ffecd2"],
        ["#d299c2", "#fef9d7", "#ffecd2"],
        ["#89f7fe", "#66a6ff", "#667eea"],
        ["#f093fb", "#f5576c", "#4facfe"]
    ]
    
    init() {
        // Default gradient with modern colors
        self.currentGradient = Gradient(
            colors: [
                GradientColor(hex: "#667eea"),
                GradientColor(hex: "#764ba2"),
                GradientColor(hex: "#f093fb")
            ],
            angle: 45,
            intensity: 1.0
        )
        
        loadFavorites()
        loadSettings()
    }
    
    func getRandomGradient() -> Gradient {
        let palette = modernColorPalettes.randomElement() ?? modernColorPalettes[0]
        let colorCount = Int.random(in: 2...3)
        let selectedColors = Array(palette.prefix(colorCount))
        
        let angle = Double.random(in: 0...360)
        let types = ["linear", "radial", "conic", "angular", "mesh"]
        let type = types.randomElement() ?? "linear"
        
        var colors: [GradientColor]
        if isOpacityMode {
            colors = selectedColors.enumerated().map { index, hex in
                let randomOpacity = Double.random(in: 0.3...1.0)
                return GradientColor(hex: hex, opacity: randomOpacity)
            }
        } else {
            colors = selectedColors.map { GradientColor(hex: $0) }
        }
        
        let intensity = Double.random(in: 0.7...1.0)
        return Gradient(type: type, colors: colors, angle: angle, intensity: intensity)
    }
    
    func generateRandomGradient() {
        withAnimation(.easeInOut(duration: 0.8)) {
            currentGradient = getRandomGradient()
        }
    }
    
    func generatePresetGradient(preset: String) {
        selectedPreset = preset
        let presetGradients = getPresetGradients()
        
        if let gradient = presetGradients[preset] {
            withAnimation(.easeInOut(duration: 0.8)) {
                currentGradient = gradient
            }
        }
    }
    
    private func getPresetGradients() -> [String: Gradient] {
        return [
            "modern": Gradient(
                colors: [
                    GradientColor(hex: "#667eea"),
                    GradientColor(hex: "#764ba2"),
                    GradientColor(hex: "#f093fb")
                ],
                angle: 45,
                name: "Modern Purple",
                intensity: 1.0
            ),
            "sunset": Gradient(
                colors: [
                    GradientColor(hex: "#ff9a9e"),
                    GradientColor(hex: "#fecfef"),
                    GradientColor(hex: "#fecfef")
                ],
                angle: 135,
                name: "Sunset",
                intensity: 0.9
            ),
            "ocean": Gradient(
                colors: [
                    GradientColor(hex: "#4facfe"),
                    GradientColor(hex: "#00f2fe"),
                    GradientColor(hex: "#43e97b")
                ],
                angle: 90,
                name: "Ocean",
                intensity: 0.8
            ),
            "fire": Gradient(
                colors: [
                    GradientColor(hex: "#fa709a"),
                    GradientColor(hex: "#fee140"),
                    GradientColor(hex: "#ff9a9e")
                ],
                angle: 180,
                name: "Fire",
                intensity: 1.0
            ),
            "forest": Gradient(
                colors: [
                    GradientColor(hex: "#a8edea"),
                    GradientColor(hex: "#fed6e3"),
                    GradientColor(hex: "#ffecd2")
                ],
                angle: 225,
                name: "Forest",
                intensity: 0.7
            )
        ]
    }
    
    func toggleFavorite() {
        if let index = favorites.firstIndex(where: { $0 == currentGradient }) {
            favorites.remove(at: index)
        } else {
            var newGradient = currentGradient
            newGradient.name = generateGradientName(for: currentGradient)
            favorites.append(newGradient)
        }
        saveFavorites()
    }
    
    func isFavorite() -> Bool {
        return favorites.contains(currentGradient)
    }
    
    func animateGradient() {
        isAnimating = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.isAnimating = false
        }
    }
    
    private func getRandomColor() -> String {
        let r = Int.random(in: 0...255)
        let g = Int.random(in: 0...255)
        let b = Int.random(in: 0...255)
        return String(format: "#%02X%02X%02X", r, g, b)
    }
    
    private func generateGradientName(for gradient: Gradient) -> String {
        let colorNames = gradient.colors.map { getColorName(for: $0.hex) }
        
        if colorNames.count == 2 {
            let color1 = colorNames[0]
            let color2 = colorNames[1]
            
            // Özel kombinasyonlar
            if color1 == "Red" && color2 == "Blue" { return "Sunset" }
            if color1 == "Blue" && color2 == "Purple" { return "Ocean" }
            if color1 == "Orange" && color2 == "Pink" { return "Sunrise" }
            if color1 == "Green" && color2 == "Blue" { return "Forest" }
            if color1 == "Purple" && color2 == "Pink" { return "Neon" }
            if color1 == "Yellow" && color2 == "Orange" { return "Fire" }
            if color1 == "Blue" && color2 == "Cyan" { return "Sky" }
            if color1 == "Red" && color2 == "Orange" { return "Flame" }
            if color1 == "Purple" && color2 == "Blue" { return "Galaxy" }
            if color1 == "Green" && color2 == "Yellow" { return "Nature" }
            
            return "\(color1) \(color2)"
        }
        
        return colorNames.joined(separator: " ")
    }
    
    private func getColorName(for hex: String) -> String {
        let color = Color(hex: hex)
        
        let components = color.cgColor?.components ?? [0, 0, 0]
        let r = components[0] * 255
        let g = components[1] * 255
        let b = components[2] * 255
        
        if r > 200 && g > 200 && b > 200 { return "White" }
        if r < 50 && g < 50 && b < 50 { return "Black" }
        if r > 200 && g < 100 && b < 100 { return "Red" }
        if r < 100 && g > 200 && b < 100 { return "Green" }
        if r < 100 && g < 100 && b > 200 { return "Blue" }
        if r > 200 && g > 200 && b < 100 { return "Yellow" }
        if r > 200 && g < 100 && b > 200 { return "Magenta" }
        if r < 100 && g > 200 && b > 200 { return "Cyan" }
        if r > 200 && g > 100 && g < 150 && b < 100 { return "Orange" }
        if r > 150 && g < 100 && b > 150 { return "Purple" }
        if r > 150 && g > 150 && b < 100 { return "Lime" }
        if r < 100 && g > 150 && b > 150 { return "Teal" }
        if r > 150 && g < 150 && b < 100 { return "Pink" }
        if r > 100 && r < 200 && g > 100 && g < 200 && b > 100 && b < 200 { return "Gray" }
        
        return "Custom"
    }
    
    private func loadFavorites() {
        if let data = userDefaults.data(forKey: "favorites"),
           let decoded = try? JSONDecoder().decode([Gradient].self, from: data) {
            favorites = decoded
        }
    }
    
    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(favorites) {
            userDefaults.set(encoded, forKey: "favorites")
        }
    }
    
    private func loadSettings() {
        isOpacityMode = userDefaults.bool(forKey: "isOpacityMode")
        selectedPreset = userDefaults.string(forKey: "selectedPreset") ?? "modern"
    }
    
    func saveSettings() {
        userDefaults.set(isOpacityMode, forKey: "isOpacityMode")
        userDefaults.set(selectedPreset, forKey: "selectedPreset")
    }
} 