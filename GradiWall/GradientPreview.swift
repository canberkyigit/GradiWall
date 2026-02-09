//
//  GradientPreview.swift
//  GradiWall
//
//  Created by Canberk Yigit on 22.07.2025.
//

import SwiftUI

struct GradientPreview: View {
    let gradient: Gradient
    let size: CGSize
    
    init(gradient: Gradient, size: CGSize = CGSize(width: 400, height: 400)) {
        self.gradient = gradient
        self.size = size
    }
    
    var body: some View {
        ZStack {
            // Clean gradient background - No particles, full screen
            gradientView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .overlay(
                    // Subtle overlay for depth
                    RoundedRectangle(cornerRadius: 24)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.1),
                                    Color.clear,
                                    Color.black.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
        }
        .background(Color.black)
    }
    
    @ViewBuilder
    private var gradientView: some View {
        switch gradient.type {
        case "linear":
            LinearGradient(
                colors: gradient.colors.map { $0.color },
                startPoint: startPoint,
                endPoint: endPoint
            )
            .animation(.easeInOut(duration: 0.8), value: gradient)
            
        case "radial":
            RadialGradient(
                colors: gradient.colors.map { $0.color },
                center: .center,
                startRadius: 0,
                endRadius: size.width / 2
            )
            .animation(.easeInOut(duration: 0.8), value: gradient)
            
        case "angular":
            AngularGradient(
                colors: gradient.colors.map { $0.color },
                center: .center,
                angle: .degrees(gradient.angle)
            )
            .animation(.easeInOut(duration: 0.8), value: gradient)
            
        case "conic":
            ConicGradient(
                colors: gradient.colors.map { $0.color },
                center: .center,
                angle: .degrees(gradient.angle)
            )
            .animation(.easeInOut(duration: 0.8), value: gradient)
            
        case "mesh":
            MeshGradient(
                colors: gradient.colors.map { $0.color },
                center: .center,
                angle: .degrees(gradient.angle)
            )
            .animation(.easeInOut(duration: 0.8), value: gradient)
            
        default:
            LinearGradient(
                colors: gradient.colors.map { $0.color },
                startPoint: startPoint,
                endPoint: endPoint
            )
            .animation(.easeInOut(duration: 0.8), value: gradient)
        }
    }
    
    private var startPoint: UnitPoint {
        let angle = gradient.angle * .pi / 180
        let x = 0.5 - 0.5 * cos(angle)
        let y = 0.5 - 0.5 * sin(angle)
        return UnitPoint(x: x, y: y)
    }
    
    private var endPoint: UnitPoint {
        let angle = gradient.angle * .pi / 180
        let x = 0.5 + 0.5 * cos(angle)
        let y = 0.5 + 0.5 * sin(angle)
        return UnitPoint(x: x, y: y)
    }
}

// Custom ConicGradient implementation
struct ConicGradient: View {
    let colors: [Color]
    let center: UnitPoint
    let angle: Angle
    
    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                let centerX = size.width * center.x
                let centerY = size.height * center.y
                let radius = min(size.width, size.height) / 2
                
                for i in 0..<360 {
                    let currentAngle = Angle(degrees: Double(i))
                    let nextAngle = Angle(degrees: Double(i + 1))
                    
                    let colorIndex = Int((Double(i) / 360.0) * Double(colors.count))
                    let color = colors[colorIndex % colors.count]
                    
                    let path = Path { path in
                        path.move(to: CGPoint(x: centerX, y: centerY))
                        path.addArc(
                            center: CGPoint(x: centerX, y: centerY),
                            radius: radius,
                            startAngle: currentAngle + angle,
                            endAngle: nextAngle + angle,
                            clockwise: false
                        )
                        path.closeSubpath()
                    }
                    
                    context.fill(path, with: .color(color))
                }
            }
        }
    }
}

// Custom MeshGradient implementation
struct MeshGradient: View {
    let colors: [Color]
    let center: UnitPoint
    let angle: Angle
    
    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                let centerX = size.width * center.x
                let centerY = size.height * center.y
                
                // Create a mesh pattern
                for x in stride(from: 0, through: size.width, by: 20) {
                    for y in stride(from: 0, through: size.height, by: 20) {
                        let distance = sqrt(pow(x - centerX, 2) + pow(y - centerY, 2))
                        let maxDistance = sqrt(pow(size.width, 2) + pow(size.height, 2)) / 2
                        let normalizedDistance = distance / maxDistance
                        
                        let colorIndex = Int(normalizedDistance * Double(colors.count))
                        let color = colors[colorIndex % colors.count]
                        
                        let rect = CGRect(x: x, y: y, width: 20, height: 20)
                        let path = Path(rect)
                        context.fill(path, with: .color(color.opacity(0.8)))
                    }
                }
            }
        }
    }
}

struct GradientPreview_Previews: PreviewProvider {
    static var previews: some View {
        GradientPreview(
            gradient: Gradient(
                colors: [
                    GradientColor(hex: "#667eea"),
                    GradientColor(hex: "#764ba2"),
                    GradientColor(hex: "#f093fb")
                ],
                angle: 45
            )
        )
    }
} 