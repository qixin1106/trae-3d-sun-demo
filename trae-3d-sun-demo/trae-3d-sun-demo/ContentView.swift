//
//  ContentView.swift
//  trae-3d-sun-demo
//
//  Created by XIN QI on 2025/11/7.
//

import SwiftUI
import SceneKit
import AppKit

struct ContentView: View {
    @State private var isAnimating = true
    
    var body: some View {
        VStack {
            SceneViewWrapper(isAnimating: $isAnimating)
                .frame(minWidth: 800, minHeight: 600)
            
            HStack {
                Toggle("暂停 / 开始动画", isOn: $isAnimating)
                    .padding()
                    .font(.title3)
            }
            .background(Color.gray.opacity(0.1))
        }
    }
}

struct SceneViewWrapper: NSViewRepresentable {
    @Binding var isAnimating: Bool
    
    private let scene = SCNScene()
    private let scnView = SCNView()
    
    // 行星数据结构
    struct PlanetData {
        let name: String
        let radiusAU: Double
        let size: CGFloat
        let textureURL: URL?
        let rotationPeriod: TimeInterval
        let revolutionPeriod: TimeInterval
        let color: NSColor
    }
    
    // 行星数据配置 - 使用NASA公开的纹理资源
    private let planetsData: [PlanetData] = [
        PlanetData(name: "水星", radiusAU: 0.39, size: 0.3, textureURL: nil as URL?, rotationPeriod: 1.5, revolutionPeriod: 2.0, color: NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)),
        PlanetData(name: "金星", radiusAU: 0.72, size: 0.45, textureURL: nil as URL?, rotationPeriod: 3.0, revolutionPeriod: 3.5, color: NSColor(red: 0.9, green: 0.8, blue: 0.4, alpha: 1.0)),
        PlanetData(name: "地球", radiusAU: 1.0, size: 0.5, textureURL: nil as URL?, rotationPeriod: 1.0, revolutionPeriod: 5.0, color: NSColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0)),
        PlanetData(name: "火星", radiusAU: 1.52, size: 0.4, textureURL: nil as URL?, rotationPeriod: 1.2, revolutionPeriod: 7.0, color: NSColor(red: 0.8, green: 0.3, blue: 0.2, alpha: 1.0)),
        PlanetData(name: "木星", radiusAU: 5.2, size: 1.2, textureURL: nil as URL?, rotationPeriod: 0.5, revolutionPeriod: 15.0, color: NSColor(red: 0.8, green: 0.6, blue: 0.3, alpha: 1.0)),
        PlanetData(name: "土星", radiusAU: 9.54, size: 1.0, textureURL: nil as URL?, rotationPeriod: 0.6, revolutionPeriod: 25.0, color: NSColor(red: 0.7, green: 0.6, blue: 0.4, alpha: 1.0)),
        PlanetData(name: "天王星", radiusAU: 19.2, size: 0.7, textureURL: nil as URL?, rotationPeriod: 0.8, revolutionPeriod: 40.0, color: NSColor(red: 0.4, green: 0.7, blue: 0.8, alpha: 1.0)),
        PlanetData(name: "海王星", radiusAU: 30.1, size: 0.65, textureURL: nil as URL?, rotationPeriod: 0.9, revolutionPeriod: 60.0, color: NSColor(red: 0.2, green: 0.3, blue: 0.8, alpha: 1.0))
    ]
    
    func makeNSView(context: Context) -> SCNView {
        setupScene()
        return scnView
    }
    
    func updateNSView(_ nsView: SCNView, context: Context) {
        // 控制所有节点的动画播放/暂停
        func updateNodeAnimations(_ node: SCNNode) {
            for key in node.animationKeys {
                if let animation = node.animation(forKey: key) as? CAAnimation {
                    animation.isPaused = !isAnimating
                }
            }
            // 递归更新子节点
            for child in node.childNodes {
                updateNodeAnimations(child)
            }
        }
        
        updateNodeAnimations(scene.rootNode)
        
        // 控制粒子系统
        for node in scene.rootNode.childNodes {
            for particleSystem in node.particleSystems {
                particleSystem.isPaused = !isAnimating
            }
            // 递归更新子节点的粒子系统
            for child in node.childNodes {
                for particleSystem in child.particleSystems {
                    particleSystem.isPaused = !isAnimating
                }
            }
        }
    }
    
    private func setupScene() {
        // 设置场景
        scnView.scene = scene
        scnView.backgroundColor = .black
        scnView.autoenablesDefaultLighting = true
        scnView.allowsCameraControl = true
        
        // 创建相机
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(x: 0, y: 50, z: 100)
        cameraNode.camera?.zFar = 200
        scene.rootNode.addChildNode(cameraNode)
        
        // 创建太阳
        let sun = SCNSphere(radius: 1.5)
        sun.firstMaterial?.diffuse.contents = NSColor.yellow
        sun.firstMaterial?.emission.contents = NSColor.yellow.withAlphaComponent(0.5)
        let sunNode = SCNNode(geometry: sun)
        sunNode.name = "太阳"
        scene.rootNode.addChildNode(sunNode)
        
        // 创建太阳围绕银河中心旋转的轨道节点
        let sunOrbitNode = SCNNode()
        sunOrbitNode.position = SCNVector3(x: 50, y: 0, z: 0) // 银河中心位置
        scene.rootNode.addChildNode(sunOrbitNode)
        
        // 将太阳添加到轨道节点
        sunNode.position = SCNVector3(x: -50, y: 0, z: 0) // 距离银河中心50AU
        sunOrbitNode.addChildNode(sunNode)
        
        // 太阳围绕银河中心公转动画
        let sunRevolution = CABasicAnimation(keyPath: "rotation")
        sunRevolution.fromValue = NSValue(scnVector4: SCNVector4(x: 0, y: 1, z: 0, w: 0))
        sunRevolution.toValue = NSValue(scnVector4: SCNVector4(x: 0, y: 1, z: 0, w: Float.pi * 2))
        sunRevolution.duration = 100.0
        sunRevolution.repeatCount = .infinity
        sunRevolution.timingFunction = CAMediaTimingFunction(name: .linear)
        sunOrbitNode.addAnimation(sunRevolution, forKey: "sunRevolution")
        
        // 创建行星
        for planetData in planetsData {
            createPlanet(planetData: planetData, sunNode: sunNode)
        }
        
        // 创建轨道线
        createOrbits()
    }
    
    private func createPlanet(planetData: PlanetData, sunNode: SCNNode) {
        // 创建行星球体
        let planet = SCNSphere(radius: planetData.size)
        
        // 设置纹理或颜色
        if let textureURL = planetData.textureURL {
            planet.firstMaterial?.diffuse.contents = textureURL
        } else {
            planet.firstMaterial?.diffuse.contents = planetData.color
        }
        
        let planetNode = SCNNode(geometry: planet)
        planetNode.name = planetData.name
        
        // 创建公转轨道节点
        let orbitNode = SCNNode()
        orbitNode.position = SCNVector3(x: 0, y: 0, z: 0)
        
        // 设置行星初始位置
        let distance = planetData.radiusAU * 5.0 // 缩放比例
        planetNode.position = SCNVector3(x: distance, y: 0, z: 0)
        
        // 自转动画
        let rotation = CABasicAnimation(keyPath: "rotation")
        rotation.fromValue = NSValue(scnVector4: SCNVector4(x: 0, y: 1, z: 0, w: 0))
        rotation.toValue = NSValue(scnVector4: SCNVector4(x: 0, y: 1, z: 0, w: Float.pi * 2))
        rotation.duration = planetData.rotationPeriod
        rotation.repeatCount = .infinity
        rotation.timingFunction = CAMediaTimingFunction(name: .linear)
        planetNode.addAnimation(rotation, forKey: "rotation")
        
        // 公转动画
        let revolution = CABasicAnimation(keyPath: "rotation")
        revolution.fromValue = NSValue(scnVector4: SCNVector4(x: 0, y: 1, z: 0, w: 0))
        revolution.toValue = NSValue(scnVector4: SCNVector4(x: 0, y: 1, z: 0, w: CGFloat.pi * 2))
        revolution.duration = planetData.revolutionPeriod
        revolution.repeatCount = .infinity
        revolution.timingFunction = CAMediaTimingFunction(name: .linear)
        orbitNode.addAnimation(revolution, forKey: "revolution")
        
        // 创建行星名称标签
        let textGeometry = SCNText(string: planetData.name, extrusionDepth: 0.1)
        textGeometry.font = NSFont.systemFont(ofSize: 0.5)
        textGeometry.firstMaterial?.diffuse.contents = NSColor.white
        textGeometry.firstMaterial?.specular.contents = NSColor.black
        
        let textNode = SCNNode(geometry: textGeometry)
        textNode.position = SCNVector3(x: planetData.size + 0.5, y: 0, z: 0)
        textNode.scale = SCNVector3(x: 1, y: 1, z: 1)
        
        // 标签始终面向相机
        let billboardConstraint = SCNBillboardConstraint()
        billboardConstraint.freeAxes = .all
        textNode.constraints = [billboardConstraint]
        
        planetNode.addChildNode(textNode)
        
        // 添加拖尾效果
        let particleSystem = SCNParticleSystem()
        particleSystem.particleLifeSpan = planetData.revolutionPeriod
        particleSystem.birthRate = 100
        particleSystem.emissionDuration = planetData.revolutionPeriod
        particleSystem.particleColor = planetData.color.withAlphaComponent(0.3)
        particleSystem.particleSize = 0.2
        particleSystem.particleVelocity = 0
        particleSystem.emitterShape = SCNSphere(radius: 0.1)
        particleSystem.blendMode = .alpha
        
        planetNode.addParticleSystem(particleSystem)
        
        // 层级结构：sunNode -> orbitNode -> planetNode
        orbitNode.addChildNode(planetNode)
        sunNode.addChildNode(orbitNode)
    }
    
    private func createOrbits() {
        for planetData in planetsData {
            let distance = planetData.radiusAU * 5.0
            let orbit = SCNTorus(ringRadius: CGFloat(distance), pipeRadius: 0.02)
            orbit.firstMaterial?.diffuse.contents = NSColor.gray.withAlphaComponent(0.3)
            orbit.firstMaterial?.specular.contents = NSColor.clear
            
            let orbitNode = SCNNode(geometry: orbit)
            orbitNode.rotation = SCNVector4(x: 1, y: 0, z: 0, w: CGFloat.pi / 2)
            scene.rootNode.addChildNode(orbitNode)
        }
    }
}

#Preview {
    ContentView()
}
