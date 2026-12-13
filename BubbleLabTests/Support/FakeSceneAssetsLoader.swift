//
//  FakeSceneAssetsLoader.swift
//  BubbleLabTests
//
//  Created by Danylo Dyachok on 26.11.2026.
//

@testable import BubbleLab

@MainActor
final class FakeSceneAssetsLoader: SceneAssetsLoaderType {
    private(set) var loadsCount = 0

    func load() async -> SceneAssets {
        loadsCount += 1

        return SceneAssets()
    }
}
