package com.example.client;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;

import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.loader.api.FabricLoader;

public class ExampleModClient implements ClientModInitializer {

	@Override
	public void onInitializeClient() {
		try {
			installShaderPack();
		} catch (IOException e) {
			System.err.println("[blackhole] could not install the shader pack: " + e.getMessage());
		}
	}

	// Copies the black hole shader into .minecraft/shaderpacks/blackhole (only if it is not there yet,
	// so any edits the player made are kept)
	private static void installShaderPack() throws IOException {
		Path shaders = FabricLoader.getInstance().getGameDir()
				.resolve("shaderpacks").resolve("blackhole").resolve("shaders");
		Files.createDirectories(shaders);

		Path target = shaders.resolve("final.fsh");
		if (Files.exists(target)) return;

		try (InputStream in = ExampleModClient.class.getResourceAsStream("/shaderpack/blackhole/shaders/final.fsh")) {
			if (in == null) return;
			Files.copy(in, target);
		}
	}
}
