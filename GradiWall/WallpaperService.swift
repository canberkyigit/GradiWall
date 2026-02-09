//
//  WallpaperService.swift
//  GradiWall
//
//  Created by Canberk Yigit on 22.07.2025.
//

import Foundation
import AppKit
import SwiftUI

class WallpaperService: ObservableObject {
    @Published var isSettingWallpaper = false
    @Published var isDownloading = false
    @Published var showSuccessMessage = false
    @Published var showErrorMessage = false
    @Published var messageText = ""
    
    func setWallpaper(gradient: Gradient) {
        print("🔄 Starting wallpaper set process...")
        isSettingWallpaper = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            print("📸 Creating wallpaper image...")
            let image = self.createWallpaperImage(from: gradient)
            print("✅ Image created successfully")
            
            DispatchQueue.main.async {
                print("💾 Saving and setting wallpaper...")
                self.saveAndSetWallpaper(image: image)
                self.isSettingWallpaper = false
                print("🏁 Wallpaper set process completed")
            }
        }
    }
    
    func downloadGradient(gradient: Gradient) {
        isDownloading = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let image = self.createWallpaperImage(from: gradient)
            
            DispatchQueue.main.async {
                self.saveToDownloads(image: image)
                self.isDownloading = false
            }
        }
    }
    
    private func createWallpaperImage(from gradient: Gradient) -> NSImage {
        let size = NSSize(width: 1920, height: 1080) // HD resolution
        let image = NSImage(size: size)
        
        image.lockFocus()
        
        // Create gradient context
        let context = NSGraphicsContext.current?.cgContext
        
        // Create gradient
        let colors = gradient.colors.map { $0.color.cgColor! }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        
        let gradientRef: CGGradient
        switch gradient.type {
        case "linear":
            let startPoint = CGPoint(
                x: size.width * (0.5 - 0.5 * cos(gradient.angle * .pi / 180)),
                y: size.height * (0.5 - 0.5 * sin(gradient.angle * .pi / 180))
            )
            let endPoint = CGPoint(
                x: size.width * (0.5 + 0.5 * cos(gradient.angle * .pi / 180)),
                y: size.height * (0.5 + 0.5 * sin(gradient.angle * .pi / 180))
            )
            gradientRef = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: nil)!
            context?.drawLinearGradient(gradientRef, start: startPoint, end: endPoint, options: [])
            
        case "radial":
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2
            gradientRef = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: nil)!
            context?.drawRadialGradient(gradientRef, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
            
        case "angular":
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2
            gradientRef = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: nil)!
            context?.drawRadialGradient(gradientRef, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
            
        default:
            let startPoint = CGPoint(
                x: size.width * (0.5 - 0.5 * cos(gradient.angle * .pi / 180)),
                y: size.height * (0.5 - 0.5 * sin(gradient.angle * .pi / 180))
            )
            let endPoint = CGPoint(
                x: size.width * (0.5 + 0.5 * cos(gradient.angle * .pi / 180)),
                y: size.height * (0.5 + 0.5 * sin(gradient.angle * .pi / 180))
            )
            gradientRef = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: nil)!
            context?.drawLinearGradient(gradientRef, start: startPoint, end: endPoint, options: [])
        }
        
        image.unlockFocus()
        return image
    }
    
    private func saveAndSetWallpaper(image: NSImage) {
        print("🖼️ Converting image to PNG data...")
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let pngData = bitmap.representation(using: .png, properties: [:]) else {
            print("❌ Failed to create image data")
            showErrorMessage = true
            messageText = "Failed to create wallpaper image"
            return
        }
        print("✅ PNG data created successfully")
        
        // Save to Downloads folder instead of Desktop
        let downloadsURL = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first!
        let fileName = "GradiWall_\(Date().timeIntervalSince1970).png"
        let fileURL = downloadsURL.appendingPathComponent(fileName)
        
        print("📁 Saving to: \(fileURL.path)")
        
        do {
            try pngData.write(to: fileURL)
            print("✅ Wallpaper saved to: \(fileURL.path)")
            
            // Set as wallpaper
            setWallpaperFromFile(fileURL)
            
            // Show success message
            showSuccessMessage = true
            messageText = "Wallpaper set successfully! Saved to Downloads"
            
        } catch {
            print("❌ Failed to save wallpaper: \(error)")
            showErrorMessage = true
            messageText = "Failed to save wallpaper: \(error.localizedDescription)"
        }
    }
    
    private func saveToDownloads(image: NSImage) {
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let pngData = bitmap.representation(using: .png, properties: [:]) else {
            print("Failed to create image data")
            showErrorMessage = true
            messageText = "Failed to create image"
            return
        }
        
        // Save to Downloads folder
        let downloadsURL = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first!
        let fileName = "GradiWall_\(Date().timeIntervalSince1970).png"
        let fileURL = downloadsURL.appendingPathComponent(fileName)
        
        do {
            try pngData.write(to: fileURL)
            print("Gradient saved to Downloads: \(fileURL.path)")
            
            // Show success message
            showSuccessMessage = true
            messageText = "Gradient saved to Downloads: \(fileName)"
            
            // Show success notification
            showDownloadNotification(fileName: fileName)
        } catch {
            print("Failed to save gradient: \(error)")
            showErrorMessage = true
            messageText = "Failed to save gradient: \(error.localizedDescription)"
        }
    }
    
    private func setWallpaperFromFile(_ fileURL: URL) {
        print("🖥️ Setting wallpaper from file: \(fileURL.path)")
        let workspace = NSWorkspace.shared
        
        // Get all screens
        let screens = NSScreen.screens
        print("📺 Found \(screens.count) screens")
        
        var successCount = 0
        for (index, screen) in screens.enumerated() {
            print("🖥️ Setting wallpaper for screen \(index + 1): \(screen)")
            do {
                try workspace.setDesktopImageURL(fileURL, for: screen, options: [:])
                print("✅ Wallpaper set successfully for screen \(index + 1)")
                successCount += 1
            } catch {
                print("❌ Failed to set wallpaper for screen \(index + 1): \(error)")
            }
        }
        
        if successCount > 0 {
            print("✅ Successfully set wallpaper for \(successCount) screen(s)")
        } else {
            print("❌ Failed to set wallpaper for any screen")
            showErrorMessage = true
            messageText = "Failed to set wallpaper. Please check permissions."
        }
    }
    
    private func showDownloadNotification(fileName: String) {
        let notification = NSUserNotification()
        notification.title = "Gradient Downloaded"
        notification.informativeText = "\(fileName) saved to Downloads folder"
        notification.soundName = NSUserNotificationDefaultSoundName
        
        NSUserNotificationCenter.default.deliver(notification)
    }
} 