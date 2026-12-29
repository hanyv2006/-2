(function () {
	"use strict";

	function hasWebGL2() {
		try {
			var canvas = document.createElement("canvas");
			return !!window.WebGL2RenderingContext && !!canvas.getContext("webgl2");
		} catch (error) {
			return false;
		}
	}

	function fitCanvasToViewport() {
		if (!document.documentElement || !document.body) return;
		document.documentElement.style.width = "100%";
		document.documentElement.style.height = "100%";
		document.body.style.width = "100vw";
		document.body.style.height = "100vh";
		document.body.style.minHeight = "100dvh";
		document.body.style.overflow = "hidden";
		var canvas = document.getElementById("canvas");
		if (canvas) {
			var width = Math.max(1, Math.floor(window.innerWidth || document.documentElement.clientWidth));
			var height = Math.max(1, Math.floor(window.innerHeight || document.documentElement.clientHeight));
			var dpr = Math.min(window.devicePixelRatio || 1, 2);
			// Match both the CSS box and backing store to the visible viewport.
			// This removes the 16:9 letterbox on landscape phones.
			canvas.width = Math.floor(width * dpr);
			canvas.height = Math.floor(height * dpr);
			canvas.style.position = "fixed";
			canvas.style.inset = "0";
			canvas.style.width = "100vw";
			canvas.style.height = "100dvh";
			canvas.style.maxWidth = "none";
			canvas.style.maxHeight = "none";
			canvas.style.minWidth = "100vw";
			canvas.style.minHeight = "100vh";
			canvas.style.display = "block";
		}
	}

	function showCompatibilityNotice() {
		if (!document.body || document.getElementById("webgl2-notice")) {
			return;
		}
		document.body.innerHTML = "";
		document.body.style.cssText = "margin:0;min-height:100vh;background:#0b1020;color:#f7f3e8;font-family:system-ui,-apple-system,Segoe UI,sans-serif;display:grid;place-items:center;padding:24px;box-sizing:border-box;";
		var panel = document.createElement("section");
		panel.id = "webgl2-notice";
		panel.style.cssText = "max-width:520px;padding:28px;border:1px solid #8d6e45;border-radius:16px;background:linear-gradient(145deg,#18243b,#101827);box-shadow:0 18px 60px #0008;text-align:center;";
		panel.innerHTML = "<div style='font-size:36px;margin-bottom:10px'>🪄</div>" +
			"<h1 style='margin:0 0 12px;font-size:24px'>青玄界 · 云栖镇</h1>" +
			"<p style='line-height:1.7;color:#d8d2c5;margin:0 0 18px'>当前浏览器没有开启 WebGL 2，Godot 4 版本暂时无法运行。请使用最新版 Chrome、Edge 或 Firefox，并在浏览器设置中开启硬件加速。</p>" +
			"<a href='../qingxuan-yunqi-town-v6/' style='display:inline-block;padding:12px 18px;border-radius:10px;background:#d59b45;color:#1b1208;text-decoration:none;font-weight:700'>打开兼容版（Phaser v6）</a>" +
			"<p style='font-size:12px;color:#9ca7b8;margin:16px 0 0'>兼容版无需 WebGL 2，可先继续游玩。</p>";
		document.body.appendChild(panel);
	}

	if (document.readyState === "loading") {
		document.addEventListener("DOMContentLoaded", fitCanvasToViewport, { once: true });
	} else {
		fitCanvasToViewport();
	}
	window.addEventListener("resize", fitCanvasToViewport);
	window.addEventListener("orientationchange", fitCanvasToViewport);
	if (window.visualViewport) window.visualViewport.addEventListener("resize", fitCanvasToViewport);

	if (!hasWebGL2()) {
		if (document.readyState === "loading") {
			document.addEventListener("DOMContentLoaded", showCompatibilityNotice, { once: true });
		} else {
			showCompatibilityNotice();
		}
	}
}());
