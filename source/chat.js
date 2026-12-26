document.addEventListener("DOMContentLoaded", () => {
  const section = document.querySelector(".cr-section");
  const chat = section.querySelector(".chat");
  chat.setAttribute("role", "region");
  chat.setAttribute("aria-labelledby", "conversation-with-the-agent");
  const track = chat.querySelector(".chat-track");
  const messages = [...track.children];
  const steps = [...section.querySelectorAll(".new-trigger")];
  track.tabIndex = 0;
  const messageOf = part => part.closest(".chat-track > *");
  const targets = steps.map(step => {
    const parts = step.dataset.highlight.split(",").map(id => document.getElementById(id));
    const selected = parts.map(messageOf);
    step.setAttribute("aria-describedby", [...new Set(selected.map(message => message.id))].join(" "));
    return {
      messages: selected,
      phrases: parts.filter(part => part.textContent),
      points: parts.map((part, index) => part.textContent ? part : selected[index])
    };
  });
  const phrases = new Set(targets.flatMap(target => target.phrases));
  const mark = step => {
    for (const phrase of phrases) phrase.classList.toggle("hl", targets[step]?.phrases.includes(phrase) ?? false);
  };
  for (const step of steps) {
    const heading = step.querySelector(".narrative > h2");
    if (!heading) continue;
    step.id = heading.parentElement.id;
    heading.parentElement.removeAttribute("id");
  }
  const count = document.createElement("div");
  count.className = "slide-number";
  section.append(count);

  const ease = t => t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
  let glide = null;
  let goal = null;
  const swing = t => (1 - Math.cos(Math.PI * t)) / 2;
  function tween(duration, draw, done, curve = ease) {
    const begin = performance.now();
    let frame = requestAnimationFrame(function tick(now) {
      const t = Math.min(1, Math.max(0, now - begin) / duration);
      draw(curve(t));
      if (t < 1) frame = requestAnimationFrame(tick);
      else done();
    });
    return {stop: () => cancelAnimationFrame(frame)};
  }
  function glideTo(stop) {
    glide?.stop();
    goal = stop;
    const root = document.documentElement;
    root.style.scrollSnapType = "none";
    const start = scrollY;
    const distance = stop.getBoundingClientRect().top;
    const leap = stop === opening || stop === steps[0] && progress() < 1;
    const duration = leap ? 1500 : Math.min(1400, 300 + Math.abs(distance) * 0.45);
    glide = tween(duration, t => scrollTo(0, start + distance * t), () => {
      root.style.scrollSnapType = "";
      glide = null;
    }, leap ? swing : ease);
  }
  let current = -1;
  const phone = matchMedia("(max-width: 760px)");
  const zoom = () => phone.matches ? {nearest: 1, roomy: 1, farthest: 1} : {nearest: 1.05, roomy: 0.92, farthest: 0.5};
  const view = {scale: 1};
  let camera = null;
  const scaleOf = () => view.scale;
  const extentOf = points => (points.at(-1).getBoundingClientRect().bottom - points[0].getBoundingClientRect().top) / scaleOf();
  const fits = points => extentOf(points) < chat.clientHeight / zoom().farthest;
  function place(scale, top) {
    view.scale = scale;
    track.style.setProperty("--chat-scale", scale);
    track.style.setProperty("--chat-x", chat.clientWidth * (1 - scale) / 2 + "px");
    track.scrollTop = top;
  }
  function frameChat(points, close = false, fromTop = false) {
    camera?.stop();
    camera = null;
    const height = chat.clientHeight;
    const box = track.getBoundingClientRect();
    const rects = points.map(point => point.getBoundingClientRect());
    const top = Math.min(...rects.map(rect => rect.top));
    const extent = (Math.max(...rects.map(rect => rect.bottom)) - top) / view.scale;
    const start = track.scrollTop + (top - box.top) / view.scale;
    const width = chat.clientWidth;
    const widest = width / (width - 2 * parseFloat(getComputedStyle(track).paddingLeft));
    const {nearest, roomy, farthest} = zoom();
    const scale = close ? Math.min(nearest, widest) : Math.max(farthest, Math.min(roomy, 0.8 * height / extent));
    const room = height / scale - extent;
    const to = [scale, room >= 0 ? start - Math.max(12, room / 2) : fromTop ? start - 12 : start + extent - height / scale + 24];
    const from = [view.scale, track.scrollTop];
    if (themeStill.matches) return place(...to);
    const duration = Math.min(1700, 700 + 600 * Math.abs(Math.log(to[0] / from[0])) + 0.25 * Math.abs(to[1] - from[1]));
    camera = tween(duration, t => place(...from.map((value, index) => value + (to[index] - value) * t)), () => {
      camera = null;
    });
  }

  const placeOf = message => messages.indexOf(message);
  const reach = [];
  for (const target of targets) reach.push(Math.max(reach.at(-1) ?? 0, ...target.messages.map(placeOf)));
  function followWriting({bottom}) {
    if (camera) return;
    const hidden = bottom + 40 - chat.getBoundingClientRect().bottom;
    if (hidden > 0) track.scrollBy({top: hidden / scaleOf(), behavior: "smooth"});
  }
  let shown = messages.findIndex(message => message.matches(".prompt")) - 1;
  let skip = new AbortController();
  let played = Promise.resolve();
  let writing = false;
  function cover() {
    messages.forEach((message, index) => message.classList.toggle("upcoming", index > shown));
  }
  const welcomes = [...track.querySelectorAll(".welcome")];
  const home = {x: 0, y: 0};
  const guests = new Map(welcomes.map(welcome => {
    const guest = themeDog(welcome.querySelector(".seat"));
    guest.show("sit 6", {side: 1});
    return [welcome, guest];
  }));
  async function enter(welcome, signal) {
    const guest = guests.get(welcome);
    const {cell} = guest;
    const {top, bottom} = chat.getBoundingClientRect();
    const floor = guest.kennel.getBoundingClientRect().top;
    const from = edge => themeScene({x: 0, y: (edge - floor) / scaleOf()}, 1, cell);
    const scene = welcomes.indexOf(welcome) % 2
      ? from(top - 20 * cell).glide(home, 560)
      : from(bottom + 60 * cell).hop(home, {rise: 34 * cell}).land();
    const landing = scene.time;
    guest.kennel.style.visibility = "";
    guest.play(scene.greet());
    await themePlay(landing, () => {}, signal);
    if (signal.aborted) guest.stop();
  }
  async function play(step, signal) {
    const fresh = chat.classList.contains("live")
      ? messages.slice(Math.max(shown, reach[step - 1] ?? shown) + 1, reach[step] + 1) : [];
    shown = Math.max(shown, reach[step]);
    writing = fresh.length > 0;
    for (const message of fresh) message.classList.add("waiting");
    cover();
    try {
      await write(step, fresh, signal);
    } finally {
      writing = false;
    }
  }
  async function write(step, fresh, signal) {
    track.getBoundingClientRect();
    await document.fonts.ready;
    const {messages: goals, points, phrases: focus} = targets[step];
    const welcome = fresh.find(message => message.matches(".welcome"));
    if (welcome) {
      guests.get(welcome).kennel.style.visibility = "hidden";
      for (const message of fresh) if (message.matches(".welcome")) message.classList.remove("waiting");
      frameChat([messages[reach[step - 1]], welcome]);
      await themePlay(1700, () => {}, signal);
      await enter(welcome, signal);
      frameChat([welcome], true);
      await themePlay(1600, () => {}, signal);
    }
    let framed = null;
    const frame = next => {
      if (next !== framed) frameChat(next, false, true);
      framed = next;
    };
    for (const [index, message] of fresh.entries()) {
      if (message.matches(".welcome")) continue;
      const typed = message.matches(".prompt");
      const previous = message.previousElementSibling;
      frame(goals.includes(message) && fits(goals) ? goals : [message]);
      if (message.matches(".hook")) await themePlay(700, () => {}, signal);
      else if (message.matches(".tool") || message.matches(".reply") && !(index && previous.matches(".reply"))) {
        await themeThink(message, previous.matches(".prompt") ? 2400 : 1200, signal);
      }
      message.classList.remove("waiting");
      if (message.matches(".hook")) continue;
      const follow = fits([message]) ? undefined : followWriting;
      await themeWrite(message, {typed, shown: ".speaker", longest: typed ? 8000 : undefined, follow, signal});
    }
    if (step === current) {
      frameChat(points, focus.length > 0);
      mark(step);
    }
  }
  const opening = document.querySelector(".opening");
  const title = opening.querySelector("#title-slide");
  let opened = true;
  const syncMotion = themePause(["dachshund", "typing"], () => !opened ? "typing" : phone.matches ? undefined : "dachshund", moves => {
    chat.classList.toggle("live", moves("typing"));
    if (!moves("typing")) skip.abort();
  });
  phone.addEventListener("change", syncMotion);
  cover();
  syncMotion();
  function watch(element, change) {
    new IntersectionObserver(entries => change(entries.at(-1).isIntersecting), {rootMargin: "-1px"}).observe(element);
  }
  watch(opening, visible => {
    opened = visible;
    syncMotion();
  });

  const bed = themeBed(title, title);
  const guest = guests.get(welcomes[0]);
  const flier = themeDog(document.body);
  flier.kennel.classList.add("flier");
  let route = "";
  let landed = 0;
  const footing = ({kennel}, stop) => {
    const {left: x, top} = kennel.getBoundingClientRect();
    return {x, y: top - stop.getBoundingClientRect().top};
  };
  function progress() {
    const from = opening.getBoundingClientRect().top;
    return Math.min(1, Math.max(0, from / (from - steps[0].getBoundingClientRect().top)));
  }
  function plan() {
    const ends = [footing(bed, opening), footing(guest, steps[0])];
    const [from, to] = landed ? ends.reverse() : ends;
    const {cell} = flier;
    const next = JSON.stringify([from, to, cell]);
    if (next === route) return;
    route = next;
    flier.play(themeScene(from, Math.sign(to.x - from.x), cell, {roof: 62 * cell})
      .hop(to, {rise: 40 * cell}).act("land 0:80"));
  }
  let scrolled = 0;
  let following = 0;
  function fly() {
    const flies = !themeStill.matches && bed.kennel.checkVisibility();
    const p = progress();
    const aloft = flies && p > 0 && p < 1;
    for (const [{kennel}, away] of [[bed, flies && p > 0], [guest, flies && p < 1], [flier, !aloft]]) kennel.style.visibility = away ? "hidden" : "";
    if (aloft) {
      plan();
      flier.seek(landed ? 1 - p : p);
      return;
    }
    landed = Math.round(p);
    if (!route) return;
    route = "";
    flier.stop();
    if (!landed) bed.settle(flier.side);
    else if (themeStill.matches) guest.show("sit 6", {side: 1});
    else guest.play(themeScene(home, flier.side, guest.cell).land().turn(1).greet());
  }
  function follow() {
    cancelAnimationFrame(following);
    following = requestAnimationFrame(() => {
      fly();
      if (route && performance.now() - scrolled < 2000) follow();
    });
  }
  addEventListener("scroll", () => {
    scrolled = performance.now();
    follow();
  }, {passive: true});
  addEventListener("resize", follow);
  themeStill.addEventListener("change", follow);
  fly();
  section.addEventListener("closeread-step", event => {
    if (event.detail === current) return;
    current = event.detail;
    count.textContent = (current + 1) + " / " + steps.length;
    for (const message of messages) {
      message.classList.toggle("in-focus", targets[current].messages.includes(message));
    }
    mark(-1);
    skip.abort();
    skip = new AbortController();
    const {signal} = skip;
    const step = current;
    played = played.then(() => play(step, signal))
      .catch(error => console.error("Step " + (step + 1) + " could not be played:", error));
  });
  const resize = new ResizeObserver(() => {
    skip.abort();
    if (current >= 0) played.then(() => frameChat(targets[current].points, targets[current].phrases.length > 0));
  });
  resize.observe(chat);

  themeShortcut("f", () => {
    const change = document.fullscreenElement ? document.exitFullscreen() : document.documentElement.requestFullscreen();
    change.catch(error => console.error("The browser refused to change full screen:", error));
  });
  const stops = [opening, ...steps, ...document.querySelectorAll(".ending")];
  function go(stop) {
    stop.focus({preventScroll: true});
    if (themeStill.matches) stop.scrollIntoView({block: "start"});
    else glideTo(stop);
  }
  opening.querySelector(".onward").addEventListener("click", event => {
    event.preventDefault();
    go(steps[0]);
  });
  for (const stop of stops) stop.tabIndex = -1;
  const finale = stops.at(-1);
  const thanks = finale.querySelector(".title-note");
  const written = themeHandwrite(thanks.querySelector(".handwritten"));
  let cheering = null;
  const parading = new Set();
  const parade = () => {
    const {width, height} = finale.getBoundingClientRect();
    let delay = 0;
    for (let index = 0; index < 14; index++) {
      const guest = themeDog(finale);
      parading.add(guest);
      const {cell} = guest;
      const side = index % 2 ? -1 : 1;
      const spot = share => ({x: (0.5 + side * share) * width, y: height + 60 * cell});
      guest.kennel.classList.add("guest");
      const scene = themeScene(spot(themeBetween(-0.55, -0.2)), side, cell).act(`leap 4:${delay}`)
        .hop(spot(themeBetween(0.2, 0.55)), {peak: 60 * cell + themeBetween(0, 0.4) * height, time: themeBetween(1700, 2500)});
      guest.play(scene, {done: () => { parading.delete(guest); guest.remove(); }});
      delay += themeBetween(60, 200);
    }
  };
  const cheer = () => {
    const again = thanks.classList.contains("visible");
    thanks.classList.add("visible");
    clearTimeout(cheering);
    if (themeStill.matches) return;
    if (again) parade();
    else cheering = setTimeout(parade, written * 1000 + 200);
  };
  const quiet = () => {
    clearTimeout(cheering);
    thanks.classList.remove("visible");
    for (const guest of parading) guest.remove();
    parading.clear();
  };
  watch(finale, visible => {
    if (!visible) quiet();
  });
  document.addEventListener("keydown", event => {
    if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;
    if (event.key !== "ArrowRight" && event.key !== "ArrowLeft") return;
    const forward = event.key === "ArrowRight";
    const at = glide ? stops.indexOf(goal) : stops.findLastIndex(stop => stop.getBoundingClientRect().top <= innerHeight / 2);
    if (forward && stops[at] === finale) {
      event.preventDefault();
      cheer();
      return;
    }
    if (forward && stops[at] === opening && !themeStill.matches && bed.element.dataset.pose === "asleep") {
      event.preventDefault();
      bed.wake();
      return;
    }
    const next = stops[at + (forward ? 1 : -1)];
    if (!next) return;
    event.preventDefault();
    if (writing && forward && stops[at] === steps[current]) {
      skip.abort();
      return;
    }
    go(next);
  });
});
