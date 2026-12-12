"use strict";

function enableProfiles(section) {
  const tablist = section.querySelector('[role="tablist"]');
  const tabs = Array.from(tablist.querySelectorAll('[role="tab"]'));
  const panels = tabs.map(tab => document.getElementById(tab.getAttribute("aria-controls")));

  function select(selected) {
    tabs.forEach((tab, index) => {
      const active = selected === index;
      tab.setAttribute("aria-selected", String(active));
      tab.tabIndex = active ? 0 : -1;
      panels[index].hidden = !active;
    });
  }

  tabs.forEach((tab, index) => {
    panels[index].setAttribute("role", "tabpanel");
    panels[index].setAttribute("aria-labelledby", tab.id);
    panels[index].tabIndex = 0;
    tab.addEventListener("click", () => select(index));
    tab.addEventListener("keydown", event => {
      let next = index;
      switch (event.key) {
        case "ArrowLeft": next = (index + tabs.length - 1) % tabs.length; break;
        case "ArrowRight": next = (index + 1) % tabs.length; break;
        case "Home": next = 0; break;
        case "End": next = tabs.length - 1; break;
        default: return;
      }
      event.preventDefault();
      select(next);
      tabs[next].focus();
    });
  });
  select(0);
  tablist.hidden = false;
  section.classList.add("is-enhanced");
}

function enableCommandCopy(section) {
  if (!navigator.clipboard?.writeText) return;

  const command = section.querySelector(".install-command");
  const button = section.querySelector(".copy-command");
  const status = section.querySelector(".copy-status");
  button.hidden = false;
  button.addEventListener("click", async () => {
    status.textContent = "";
    try {
      await navigator.clipboard.writeText(command.textContent.trim());
      status.textContent = "Copied to clipboard.";
    } catch {
      status.textContent = "Couldn’t copy. Select the command to copy it manually.";
    }
  });
}

function enableDemo(figure) {
  const stage = figure.querySelector(".oil-stage");
  const image = stage.querySelector("img");
  const motionQuery = matchMedia("(prefers-reduced-motion: reduce)");
  const surface = typeof OilSurface === "function" ? new OilSurface(stage) : null;
  const controls = document.querySelectorAll(".demo-toggle");
  const motionButton = figure.querySelector(".motion-toggle");
  const status = document.getElementById("demo-status");
  const phrase = document.getElementById("demo-phrase");
  const clock = document.getElementById("demo-time");
  const announcement = document.getElementById("demo-announcement");
  const duration = 7000;
  const corrected = "Meet me at four.";
  const spoken = "Meet me at three, actually four.";
  const frames = [
    { at: 0, stage: "listening", label: "Listening", text: "…" },
    { at: 420, stage: "listening", label: "Listening", text: "Meet me" },
    { at: 1050, stage: "listening", label: "Listening", text: "Meet me at three" },
    { at: 2250, stage: "listening", label: "Listening", text: "Meet me at three, actually" },
    { at: 3070, stage: "listening", label: "Listening", text: spoken },
    { at: 4000, stage: "processing", label: "Transcribing…", text: spoken },
    { at: 4850, stage: "cleaning", label: "Cleaning up…", text: spoken },
    { at: 5950, stage: "done", label: "At your cursor", text: corrected }
  ];

  let playing = false;
  let motionPaused = false;
  let reducedMotion = motionQuery.matches;
  let visible = false;
  let drawable = false;
  let elapsed = 0;
  let surfaceTime = 0;
  let lastTime = null;
  let request = 0;
  let currentFrame = -1;

  function motionAllowed() { return !reducedMotion && !motionPaused; }

  function setControls() {
    const finished = elapsed >= duration;
    let label = "Play the demo";
    if (playing) label = "Pause demo";
    else if (finished) label = "Replay demo";
    else if (elapsed > 0) label = "Resume demo";
    const icon = playing ? "pause" : finished ? "replay" : "play";
    controls.forEach(button => {
      const text = button.querySelector("span");
      if (text) text.textContent = label;
      button.setAttribute("aria-label", label);
      button.querySelector("use").setAttribute("href", "#i-" + icon);
    });
  }

  function showFrame() {
    let index = frames.length - 1;
    while (index > 0 && elapsed < frames[index].at) index--;
    if (index !== currentFrame) {
      const frame = frames[index];
      if (frame.stage !== figure.dataset.stage) {
        announcement.textContent = frame.stage === "done" ? "Inserted sample. " + corrected : frame.label;
      }
      figure.dataset.stage = frame.stage;
      status.textContent = frame.label;
      phrase.textContent = frame.text;
      currentFrame = index;
    }
    clock.textContent = "0:0" + Math.floor(elapsed / 1000);
    figure.style.setProperty("--progress", elapsed / duration);
  }

  function tick(time) {
    request = 0;
    if (lastTime === null) lastTime = time;
    const delta = time - lastTime;
    if (delta >= 1000 / 30) {
      lastTime = time;
      if (playing) {
        elapsed = Math.min(duration, elapsed + delta);
        showFrame();
        if (elapsed === duration) {
          playing = false;
          setControls();
        }
      }
      if (motionAllowed() && drawable) {
        surfaceTime += delta / 1000;
        const level = playing && figure.dataset.stage === "listening"
          ? .5 + .4 * Math.sin(surfaceTime * 13) : 0;
        surface.draw(surfaceTime, level);
      }
    }
    sync();
  }

  function sync() {
    const inView = visible && !document.hidden;
    const moving = inView && motionAllowed();
    figure.toggleAttribute("data-moving", moving);
    figure.toggleAttribute("data-running", inView && playing && motionAllowed());
    if (inView && (playing || (moving && drawable))) {
      if (!request) request = requestAnimationFrame(tick);
    } else {
      cancelAnimationFrame(request);
      request = 0;
      lastTime = null;
    }
  }

  function resize() {
    drawable = Boolean(surface?.light?.createConicGradient && surface.resize());
    if (drawable) surface.draw(surfaceTime, 0);
    figure.toggleAttribute("data-rendered", drawable);
    sync();
  }

  function motionChanged() {
    motionButton.hidden = reducedMotion;
    const label = motionPaused ? "Resume oil animation" : "Pause oil animation";
    motionButton.toggleAttribute("data-paused", motionPaused);
    motionButton.setAttribute("aria-label", label);
    motionButton.title = label;
    sync();
  }

  figure.querySelector(".sample-track").hidden = false;
  figure.querySelector(".sample-time").hidden = false;
  controls.forEach(button => {
    button.hidden = false;
    button.addEventListener("click", () => {
      if (elapsed >= duration) {
        elapsed = 0;
        currentFrame = -1;
      }
      playing = !playing;
      if (playing) {
        showFrame();
        const bounds = stage.getBoundingClientRect();
        if (bounds.top > innerHeight * .8 || bounds.bottom < 0) {
          figure.scrollIntoView({ block: "center", behavior: reducedMotion ? "instant" : "smooth" });
        }
      } else {
        announcement.textContent = "Sample paused.";
      }
      setControls();
      sync();
    });
  });
  motionButton.addEventListener("click", () => {
    motionPaused = !motionPaused;
    motionChanged();
  });
  motionQuery.addEventListener("change", event => {
    reducedMotion = event.matches;
    motionChanged();
  });
  document.addEventListener("visibilitychange", sync);
  new IntersectionObserver(entries => {
    visible = entries[0].isIntersecting;
    sync();
  }).observe(figure);
  new ResizeObserver(resize).observe(stage);
  image.addEventListener("load", resize);
  if (image.complete) resize();
  motionChanged();
}

enableProfiles(document.getElementById("profiles"));
enableCommandCopy(document.getElementById("get-lowkey"));
enableDemo(document.getElementById("demo"));
