// The artwork supplies the reflections. The native pill's two waves move its surface.
class OilSurface {
  constructor(stage) {
    this.stage = stage;
    this.image = stage.querySelector("img");
    this.canvas = stage.querySelector("canvas");
    this.context = this.canvas.getContext("2d");
    this.plate = document.createElement("canvas");
    this.reflection = document.createElement("canvas");
    this.light = this.reflection.getContext("2d");
  }

  resize() {
    if (!this.context || !this.light || !this.image.naturalWidth) return false;

    const width = Math.min(1100, Math.round(this.stage.clientWidth * Math.min(devicePixelRatio, 1.5)));
    if (!width) return false;
    const height = Math.round(width * 3 / 4);
    const sameSource = this.source === this.image.currentSrc;
    if (width === this.plate.width && sameSource) return true;

    for (const canvas of [this.plate, this.canvas, this.reflection]) {
      canvas.width = width;
      canvas.height = height;
    }
    const plateContext = this.plate.getContext("2d");
    plateContext.drawImage(this.image, 0, 0, width, height);
    this.source = this.image.currentSrc;
    return true;
  }

  draw(seconds, level) {
    const ctx = this.context;
    const { width, height } = this.plate;
    const turn = 2 * Math.PI;
    const flow = turn * seconds / 4;
    const amplitude = height * (.008 + .018 * level);
    const wave = (x, y) => .62 * Math.sin(turn * (1.3 * x + .32 * y) - flow)
      + .38 * Math.sin(turn * (.47 * x - .72 * y) + 2 * flow);

    ctx.clearRect(0, 0, width, height);
    // Adjacent strips share integer edges so the alpha silhouette stays continuous.
    const strips = Math.ceil(width / 6);
    let sourceLeft = 0;
    let destLeft = 0;
    for (let i = 1; i <= strips; i++) {
      const u = i / strips;
      const middle = (i - .5) / strips;
      const sourceRight = Math.round(u * width);
      const destRight = Math.round(u * width + Math.sin(Math.PI * u) * wave(u, .5) * amplitude);
      const top = wave(middle, 0) * amplitude;
      const bottom = height + wave(middle, 1) * amplitude;
      ctx.drawImage(this.plate, sourceLeft, 0, sourceRight - sourceLeft, height,
        destLeft, top, destRight - destLeft, bottom - top);
      sourceLeft = sourceRight;
      destLeft = destRight;
    }

    // Add light back from the photographed silver rim. The black center stays dark.
    const light = this.light;
    light.clearRect(0, 0, width, height);
    light.drawImage(this.canvas, 0, 0);
    const angle = turn * seconds / 2.4;
    const sheen = light.createConicGradient(angle, width * .51, height * .54);
    sheen.addColorStop(0, "rgba(255,255,255,.65)");
    sheen.addColorStop(.13, "transparent");
    sheen.addColorStop(.46, "transparent");
    sheen.addColorStop(.54, "rgba(255,255,255,.45)");
    sheen.addColorStop(.68, "transparent");
    sheen.addColorStop(.88, "transparent");
    sheen.addColorStop(1, "rgba(255,255,255,.65)");
    light.globalCompositeOperation = "destination-in";
    light.fillStyle = sheen;
    light.fillRect(0, 0, width, height);
    light.globalCompositeOperation = "source-over";
    ctx.globalCompositeOperation = "lighter";
    ctx.globalAlpha = .35;
    ctx.drawImage(this.reflection, 0, 0);
    ctx.globalAlpha = 1;
    ctx.globalCompositeOperation = "source-over";

    this.canvas.hidden = false;
    this.stage.classList.add("has-renderer");
  }
}
