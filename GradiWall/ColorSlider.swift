//
//  ColorSlider.swift
//  GradiWall
//
//  Created by Canberk Yigit on 22.07.2025.
//

import SwiftUI

struct ColorSlider: View {
    @Binding var color: GradientColor
    let label: String
    let isCollapsed: Bool
    
    @State private var hexInput: String = ""
    @State private var isEditingHex: Bool = false
    @State private var isHovered: Bool = false
    
    init(color: Binding<GradientColor>, label: String, isCollapsed: Bool = false) {
        self._color = color
        self.label = label
        self.isCollapsed = isCollapsed
    }
    
    var body: some View {
        if isCollapsed {
            modernCollapsedView
        } else {
            modernExpandedView
        }
    }
    
    private var modernCollapsedView: some View {
        VStack(spacing: 8) {
            HStack {
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: { isEditingHex = true }) {
                    Text(color.hex)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: color.hex))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                )
                        )
                }
            }
            
            RoundedRectangle(cornerRadius: 12)
                .fill(color.color)
                .frame(height: 20)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.4), lineWidth: 1)
                )
                .shadow(color: color.color.opacity(0.3), radius: 4, x: 0, y: 2)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .popover(isPresented: $isEditingHex) {
            modernHexEditorView
        }
    }
    
    private var modernExpandedView: some View {
        VStack(spacing: 16) {
            HStack {
                Text(label)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: { isEditingHex = true }) {
                    Text(color.hex)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color(hex: color.hex))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                )
                        )
                }
            }
            
            // RGB Sliders with modern design
            VStack(spacing: 12) {
                modernSliderRow(label: "R", value: Binding(
                    get: { Double(color.rgb.r) },
                    set: { color = color.withRGB(r: Int($0), g: color.rgb.g, b: color.rgb.b) }
                ), color: color.color)
                
                modernSliderRow(label: "G", value: Binding(
                    get: { Double(color.rgb.g) },
                    set: { color = color.withRGB(r: color.rgb.r, g: Int($0), b: color.rgb.b) }
                ), color: color.color)
                
                modernSliderRow(label: "B", value: Binding(
                    get: { Double(color.rgb.b) },
                    set: { color = color.withRGB(r: color.rgb.r, g: color.rgb.g, b: Int($0)) }
                ), color: color.color)
                
                modernSliderRow(label: "O", value: Binding(
                    get: { color.opacity },
                    set: { color.opacity = $0 }
                ), color: color.color, range: 0...1, step: 0.01)
            }
            
            RoundedRectangle(cornerRadius: 12)
                .fill(color.color)
                .frame(height: 24)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.4), lineWidth: 1)
                )
                .shadow(color: color.color.opacity(0.3), radius: 6, x: 0, y: 3)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .popover(isPresented: $isEditingHex) {
            modernHexEditorView
        }
    }
    
    private func modernSliderRow(label: String, value: Binding<Double>, color: Color, range: ClosedRange<Double> = 0...255, step: Double = 1) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 18)
            
            ZStack {
                // Background track
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 6)
                
                // Progress track
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.6), color],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: CGFloat((value.wrappedValue - range.lowerBound) / (range.upperBound - range.lowerBound)) * 200, height: 6)
                    .animation(.easeInOut(duration: 0.2), value: value.wrappedValue)
                
                // Slider thumb
                Circle()
                    .fill(color)
                    .frame(width: 16, height: 16)
                    .shadow(color: color.opacity(0.5), radius: 4, x: 0, y: 2)
                    .offset(x: CGFloat((value.wrappedValue - range.lowerBound) / (range.upperBound - range.lowerBound)) * 200 - 100)
                    .animation(.easeInOut(duration: 0.2), value: value.wrappedValue)
            }
            .frame(width: 200)
            .gesture(
                DragGesture()
                    .onChanged { gesture in
                        let percentage = (gesture.location.x + 100) / 200
                        let clampedPercentage = max(0, min(1, percentage))
                        let newValue = range.lowerBound + (range.upperBound - range.lowerBound) * clampedPercentage
                        value.wrappedValue = newValue
                    }
            )
            
            Text("\(Int(value.wrappedValue))")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
                .frame(width: 32)
        }
    }
    
    private var modernHexEditorView: some View {
        VStack(spacing: 24) {
            Text("Edit Hex Color")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 16) {
                TextField("Hex Color", text: $hexInput)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onAppear {
                        hexInput = color.hex
                    }
                
                // Color preview
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: hexInput))
                    .frame(height: 40)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            }
            
            HStack(spacing: 16) {
                Button("Cancel") {
                    isEditingHex = false
                }
                .buttonStyle(.bordered)
                
                Button("Save") {
                    if isValidHex(hexInput) {
                        color.hex = hexInput.uppercased()
                    }
                    isEditingHex = false
                }
                .buttonStyle(.borderedProminent)
                .disabled(!isValidHex(hexInput))
            }
        }
        .padding()
        .frame(width: 300)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private func isValidHex(_ hex: String) -> Bool {
        let pattern = "^#[0-9A-F]{6}$"
        return hex.range(of: pattern, options: .regularExpression) != nil
    }
} 