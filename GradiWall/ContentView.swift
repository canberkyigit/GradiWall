//
//  ContentView.swift
//  GradiWall
//
//  Created by Canberk Yigit on 22.07.2025.
//

import SwiftUI

struct ContentView: View {
    @State private var currentGradient = Gradient(
        colors: [
            GradientColor(hex: "#667eea", opacity: 0.0), // Gece modu için ilk renk opacity 0
            GradientColor(hex: "#764ba2", opacity: 1.0)
        ],
        angle: 45
    )
    @State private var colorCount = 2 // Default 2 renk
    @State private var isDarkMode = true // Default gece modu açık
    @State private var showColors = false // Renk gösterme modu
    @StateObject private var wallpaperService = WallpaperService()
    
    // Color component enum
    enum ColorComponent {
        case red, green, blue
    }
    
    var body: some View {
        ZStack {
            // Static Background - Tüm arka planı kaplıyor
            staticBackground
                .ignoresSafeArea()
            
            // Gradient Display - Tam ekran, VStack yok
            ZStack {
                // Gradient Display - Tam ekran
                GradientPreview(gradient: currentGradient, size: CGSize(width: 800, height: 500))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.3), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                // Mouse pozisyonuna göre gradient açısını hesapla
                                let center = CGPoint(x: 400, y: 250) // Gradient merkezi
                                let mousePosition = value.location
                                
                                // Mouse pozisyonundan açıyı hesapla
                                let deltaX = mousePosition.x - center.x
                                let deltaY = mousePosition.y - center.y
                                let angle = atan2(deltaY, deltaX) * 180 / .pi
                                
                                // Açıyı 0-360 arasına normalize et
                                let normalizedAngle = (angle + 360).truncatingRemainder(dividingBy: 360)
                                
                                withAnimation(.easeInOut(duration: 0.1)) {
                                    currentGradient.angle = normalizedAngle
                                }
                            }
                    )
                
                // Floating Action Buttons
                VStack {
                    // Top Action Buttons - Sadece Favorite butonu
                    HStack {
                        Spacer()
                        
                        // Favorite Button - Sağ üst
                        GlassmorphicButton(
                            icon: "heart",
                            color: .white,
                            action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    // Favorite action
                                }
                            }
                        )
                    }
                    .padding(.horizontal, 28)
                    .padding(.top, 28)
                    
                    Spacer()
                    
                    // Bottom Action Buttons - Alt orta, yan yana
                    HStack(spacing: 20) {
                        modernWallpaperButton
                        modernRandomButton
                        modernColorCountButton
                        modernDarkModeButton
                        modernDownloadButton
                        modernEyedropperButton
                    }
                    .padding(.bottom, 28)
                }
            }
        }
        .frame(width: 800, height: 500) // MacBook gibi yatay dikdörtgen
        .background(
            // Static gradient arka plan tüm uygulamayı kaplıyor
            LinearGradient(
                colors: [
                    Color(hex: "#0F0F23"),
                    Color(hex: "#1A1A2E"),
                    Color(hex: "#16213E")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(loadingOverlay)
        .overlay(colorsOverlay)
        .overlay(successErrorOverlay)
    }
    
    private var staticBackground: some View {
        // Static gradient background - Animasyon yok
        LinearGradient(
            colors: [
                Color(hex: "#0F0F23"),
                Color(hex: "#1A1A2E"),
                Color(hex: "#16213E")
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var loadingOverlay: some View {
        Group {
            if wallpaperService.isSettingWallpaper {
                ZStack {
                    Color.black.opacity(0.7)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        
                        Text("Setting Wallpaper...")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }
    
    private var colorsOverlay: some View {
        Group {
            if showColors {
                VStack {
                    Spacer()
                    colorsPanel
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: showColors)
            }
        }
    }
    
    private var colorsPanel: some View {
        VStack(spacing: 12) {
            Text("Gradient Colors")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            
            HStack(spacing: 16) {
                ForEach(0..<currentGradient.colors.count, id: \.self) { index in
                    colorEditorView(for: index)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.9))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.bottom, 100)
    }
    
    private func colorEditorView(for index: Int) -> some View {
        VStack(spacing: 8) {
            Text("Color \(index + 1)")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white.opacity(0.9))
            
            RoundedRectangle(cornerRadius: 8)
                .fill(currentGradient.colors[index].color)
                .frame(width: 80, height: 40)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
            
            colorSliders(for: index)
            
            Text(currentGradient.colors[index].hex)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private func colorSliders(for index: Int) -> some View {
        VStack(spacing: 6) {
            // Red Slider
            colorSlider(title: "R", value: Double(currentGradient.colors[index].rgb.r), color: .red) { newValue in
                updateColorValue(index: index, component: .red, value: Int(newValue))
            }
            
            // Green Slider
            colorSlider(title: "G", value: Double(currentGradient.colors[index].rgb.g), color: .green) { newValue in
                updateColorValue(index: index, component: .green, value: Int(newValue))
            }
            
            // Blue Slider
            colorSlider(title: "B", value: Double(currentGradient.colors[index].rgb.b), color: .blue) { newValue in
                updateColorValue(index: index, component: .blue, value: Int(newValue))
            }
            
            // Opacity Slider
            colorSlider(title: "Opacity", value: currentGradient.colors[index].opacity, color: .gray, range: 0...1, format: "%.2f") { newValue in
                updateOpacity(index: index, value: newValue)
            }
        }
        .frame(width: 160)
    }
    
    private func colorSlider(title: String, value: Double, color: Color, range: ClosedRange<Double> = 0...255, format: String = "%.0f", onChange: @escaping (Double) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(color)
                
                Spacer()
                
                Text(String(format: format, value))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Slider(
                value: Binding(
                    get: { value },
                    set: { onChange($0) }
                ),
                in: range,
                step: range == 0...1 ? 0.01 : 1
            )
            .accentColor(color)
        }
    }
    
    private var successErrorOverlay: some View {
        Group {
            if wallpaperService.showSuccessMessage {
                VStack {
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.system(size: 20))
                        
                        Text(wallpaperService.messageText)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.green.opacity(0.5), lineWidth: 1)
                            )
                    )
                    .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: wallpaperService.showSuccessMessage)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                        withAnimation {
                            wallpaperService.showSuccessMessage = false
                        }
                    }
                }
            }
            
            if wallpaperService.showErrorMessage {
                VStack {
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                            .font(.system(size: 20))
                        
                        Text(wallpaperService.messageText)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.red.opacity(0.5), lineWidth: 1)
                            )
                    )
                    .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: wallpaperService.showErrorMessage)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                        withAnimation {
                            wallpaperService.showErrorMessage = false
                        }
                    }
                }
            }
        }
    }
    
    private var modernRandomButton: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.5)) {
                // Generate truly random RGB gradient
                let randomColors = generateRandomRGBColors()
                
                currentGradient = Gradient(
                    colors: randomColors,
                    angle: Double.random(in: 0...360)
                )
            }
        }) {
            // Sadece logo - text yok
            Image(systemName: "shuffle")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#667eea").opacity(0.9),
                                    Color(hex: "#764ba2").opacity(0.9),
                                    Color(hex: "#f093fb").opacity(0.9)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
                .shadow(color: Color(hex: "#667eea").opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(1.0)
    }
    
    // Gerçek RGB formatında random renkler üreten fonksiyon
    private func generateRandomRGBColors() -> [GradientColor] {
        // colorCount state'ini kullan (minimum 2, maksimum 6)
        let numberOfColors = max(2, min(6, colorCount))
        
        var colors: [GradientColor] = []
        
        // Gece modu açıkken hangi rengin opacity'si 0 olacağını belirle
        let darkColorIndex = isDarkMode ? Int.random(in: 0..<numberOfColors) : -1
        
        for i in 0..<numberOfColors {
            // Tamamen random RGB değerleri
            let r = Int.random(in: 0...255)
            let g = Int.random(in: 0...255)
            let b = Int.random(in: 0...255)
            
            let hexString = String(format: "#%02X%02X%02X", r, g, b)
            
            // Gece modu açıkken sadece bir rengin opacity'sini 0 yap
            let opacity: Double = (isDarkMode && i == darkColorIndex) ? 0.0 : 1.0
            
            colors.append(GradientColor(hex: hexString, opacity: opacity))
        }
        
        return colors
    }
    
    private var modernWallpaperButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                // Set as wallpaper action
                wallpaperService.setWallpaper(gradient: currentGradient)
            }
        }) {
            // Sadece logo - text yok
            Image(systemName: "desktopcomputer")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#FF6B6B").opacity(0.9),
                                    Color(hex: "#4ECDC4").opacity(0.9),
                                    Color(hex: "#45B7D1").opacity(0.9)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
                .shadow(color: Color(hex: "#FF6B6B").opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(wallpaperService.isSettingWallpaper)
    }
    
    private var modernColorCountButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                // Increment color count (2-6 arası)
                colorCount = colorCount >= 6 ? 2 : colorCount + 1
            }
        }) {
            // Renk sayısını göster
            Text("\(colorCount)")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#4CAF50").opacity(0.9),
                                    Color(hex: "#81C784").opacity(0.9),
                                    Color(hex: "#A5D6A7").opacity(0.9)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
                .shadow(color: Color(hex: "#4CAF50").opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(1.0)
    }
    
    private var modernDarkModeButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                // Toggle dark mode
                isDarkMode.toggle()
                
                // Gece modunda gradient'i güncelle
                if isDarkMode {
                    applyDarkModeToGradient()
                } else {
                    applyLightModeToGradient()
                }
            }
        }) {
            // Gece/gündüz ikonu
            Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#FF9800").opacity(0.9),
                                    Color(hex: "#FFB74D").opacity(0.9),
                                    Color(hex: "#FFCC02").opacity(0.9)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
                .shadow(color: Color(hex: "#FF9800").opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(1.0)
    }
    
    private var modernDownloadButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                wallpaperService.downloadGradient(gradient: currentGradient)
            }
        }) {
            // Sadece logo - text yok
            Image(systemName: "arrow.down.circle.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#4CAF50").opacity(0.9),
                                    Color(hex: "#81C784").opacity(0.9),
                                    Color(hex: "#A5D6A7").opacity(0.9)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
                .shadow(color: Color(hex: "#4CAF50").opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(wallpaperService.isSettingWallpaper)
    }
    
    private var modernEyedropperButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                showColors.toggle()
            }
        }) {
            // Sadece logo - text yok
            Image(systemName: "eyedropper.full")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#FF6B6B").opacity(0.9),
                                    Color(hex: "#4ECDC4").opacity(0.9),
                                    Color(hex: "#45B7D1").opacity(0.9)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
                .shadow(color: Color(hex: "#FF6B6B").opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(1.0)
    }
    
    // Gece modu - gradient'teki bir rengin opacity'sini 0 yap
    private func applyDarkModeToGradient() {
        var newColors = currentGradient.colors
        
        // İlk rengin opacity'sini 0 yap (daha koyu)
        if !newColors.isEmpty {
            newColors[0] = GradientColor(hex: newColors[0].hex, opacity: 0.0)
        }
        
        currentGradient = Gradient(
            colors: newColors,
            angle: currentGradient.angle
        )
    }
    
    // Gündüz modu - tüm renklerin opacity'sini 1 yap
    private func applyLightModeToGradient() {
        var newColors = currentGradient.colors
        
        // Tüm renklerin opacity'sini 1 yap
        for i in 0..<newColors.count {
            newColors[i] = GradientColor(hex: newColors[i].hex, opacity: 1.0)
        }
        
        currentGradient = Gradient(
            colors: newColors,
            angle: currentGradient.angle
        )
    }
    
    // Renk değerini güncelle
    private func updateColorValue(index: Int, component: ColorComponent, value: Int) {
        var newColors = currentGradient.colors
        
        if index < newColors.count {
            let currentRGB = newColors[index].rgb
            let newRGB: (r: Int, g: Int, b: Int)
            
            switch component {
            case .red:
                newRGB = (r: value, g: currentRGB.g, b: currentRGB.b)
            case .green:
                newRGB = (r: currentRGB.r, g: value, b: currentRGB.b)
            case .blue:
                newRGB = (r: currentRGB.r, g: currentRGB.g, b: value)
            }
            
            // withRGB fonksiyonunu kullan
            newColors[index] = newColors[index].withRGB(r: newRGB.r, g: newRGB.g, b: newRGB.b)
            
            currentGradient = Gradient(
                colors: newColors,
                angle: currentGradient.angle
            )
        }
    }
    
    // Opacity değerini güncelle
    private func updateOpacity(index: Int, value: Double) {
        var newColors = currentGradient.colors
        
        if index < newColors.count {
            newColors[index].opacity = value
            currentGradient = Gradient(
                colors: newColors,
                angle: currentGradient.angle
            )
        }
    }
}

struct GlassmorphicButton: View {
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(.regularMaterial)
                    .frame(width: 48, height: 48)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
                
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(color)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(1.0)
        .animation(.easeInOut(duration: 0.2), value: color)
    }
}

// Color extension for hex string
extension Color {
    var hexString: String {
        let components = self.cgColor?.components ?? [0, 0, 0]
        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}

#Preview {
    ContentView()
}
