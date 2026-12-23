(function () {
  var tabs = document.querySelectorAll("[data-cl-tab]");
  if (tabs.length) {
    function show(id) {
      tabs.forEach(function (tab) {
        tab.classList.toggle("is-on", tab.getAttribute("data-cl-tab") === id);
      });
      document.querySelectorAll("[data-cl-panel]").forEach(function (panel) {
        var on = panel.getAttribute("data-cl-panel") === id;
        panel.classList.toggle("is-on", on);
        if (on) panel.removeAttribute("hidden");
        else panel.setAttribute("hidden", "");
      });
    }

    tabs.forEach(function (tab) {
      tab.addEventListener("click", function () {
        show(tab.getAttribute("data-cl-tab"));
      });
    });

    if (window.location.hash === "#pending") show("pending");
  }

  var links = document.querySelectorAll("[data-lightbox]");
  if (links.length) {
    var box = document.createElement("div");
    box.className = "lightbox";
    box.hidden = true;
    box.innerHTML = "<img alt=\"\">";
    document.body.appendChild(box);
    var img = box.querySelector("img");

    function close() {
      box.hidden = true;
      img.removeAttribute("src");
    }

    links.forEach(function (link) {
      link.addEventListener("click", function (event) {
        event.preventDefault();
        img.src = link.getAttribute("href");
        img.alt = (link.querySelector("img") && link.querySelector("img").alt) || "";
        box.hidden = false;
      });
    });

    box.addEventListener("click", close);
    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape") close();
    });
  }

  var RAW = "https://raw.githubusercontent.com/RickyBry/OneWoW_Suite/main/";
  var API = "https://api.github.com/repos/RickyBry/OneWoW_Suite";
  var CACHE_KEY = "wow2-live-v1";
  var CACHE_MS = 5 * 60 * 1000;
  var WIKI_HREF = {
    Home: "index.html",
    Install: "docs/install/index.html",
    "Getting-Started": "docs/getting-started/index.html",
    "Slash-Commands": "docs/slash-commands/index.html",
    "Release-Notes": "changelog/index.html",
    Bags: "features/bags/index.html",
    "Bags-Search-Syntax": "docs/search-syntax/index.html",
    QoL: "features/qol/index.html",
    AltTracker: "features/alttracker/index.html",
    Catalog: "features/catalog/index.html",
    Trackers: "features/trackers/index.html",
    Notes: "features/notes/index.html",
    "Shopping-List": "features/shopping-list/index.html",
    Mail: "features/mail/index.html",
    "Direct-Deposit": "features/direct-deposit/index.html",
    DevTool: "features/devtool/index.html",
    FAQ: "docs/faq/index.html",
    Developers: "docs/developers/index.html",
    About: "about/index.html",
    Compare: "compare/index.html",
  };

  var locale = document.body.getAttribute("data-locale") || "";
  var liveError = document.body.getAttribute("data-live-error") || "";

  function cacheGet() {
    try {
      var raw = sessionStorage.getItem(CACHE_KEY);
      if (!raw) return null;
      var obj = JSON.parse(raw);
      if (!obj || Date.now() - obj.t > CACHE_MS) return null;
      return obj.d || null;
    } catch (err) {
      return null;
    }
  }

  function cacheSet(data) {
    try {
      sessionStorage.setItem(CACHE_KEY, JSON.stringify({ t: Date.now(), d: data }));
    } catch (err) {}
  }

  function fetchText(url, accept) {
    return fetch(url, { headers: { Accept: accept || "text/plain" } }).then(function (resp) {
      if (!resp.ok) throw new Error(String(resp.status));
      return resp.text();
    });
  }

  function escapeHtml(text) {
    return String(text)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;");
  }

  function archiveSlug(version) {
    return version.toLowerCase().replace(/\./g, "-");
  }

  function rewriteHref(target) {
    var raw = String(target || "").trim();
    if (!raw) return "#";
    if (/^(https?:|mailto:|#)/i.test(raw)) return raw;
    if (/^javascript:/i.test(raw)) return "#";
    var page = raw.split("#", 1)[0].replace(/\.md$/i, "");
    var hash = raw.indexOf("#") >= 0 ? raw.slice(raw.indexOf("#")) : "";
    var archive = page.match(/^Release-Notes-(R[\d.]+)$/);
    if (archive) return locale + "changelog/" + archiveSlug(archive[1]) + "/index.html" + hash;
    if (page === "MODULES" || /(?:^|\/)MODULES$/.test(page) || /OneWoW_QoL\/MODULES$/.test(page)) {
      return locale + "features/qol/modules/index.html" + hash;
    }
    if (WIKI_HREF[page]) return locale + WIKI_HREF[page] + hash;
    return raw;
  }

  function inlineMd(text) {
    var s = escapeHtml(text);
    s = s.replace(/`([^`]+)`/g, "<code>$1</code>");
    s = s.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
    s = s.replace(/\[([^\]]+)\]\(([^)]+)\)/g, function (_, label, href) {
      var dest = rewriteHref(href);
      var extra = /^(https?:)/i.test(dest) ? ' rel="noopener"' : "";
      return '<a href="' + dest.replace(/"/g, "&quot;") + '"' + extra + ">" + label + "</a>";
    });
    s = s.replace(/\*([^*\n]+)\*/g, "<em>$1</em>");
    return s;
  }

  function mdToHtml(md) {
    var lines = String(md || "").replace(/\r\n/g, "\n").split("\n");
    var out = [];
    var i = 0;

    function flushPara(buf) {
      if (!buf.length) return;
      out.push("<p>" + inlineMd(buf.join(" ")) + "</p>");
      buf.length = 0;
    }

    function listLevel(line) {
      var m = line.match(/^((?:  )*)[-*] (.+)$/);
      return m ? m[1].length / 2 : -1;
    }

    while (i < lines.length) {
      var line = lines[i];
      if (!line.trim()) {
        i += 1;
        continue;
      }
      if (/^---+$/.test(line.trim())) {
        out.push("<hr>");
        i += 1;
        continue;
      }
      var head = line.match(/^(#{1,4}) (.+)$/);
      if (head) {
        var tag = "h" + head[1].length;
        out.push("<" + tag + ">" + inlineMd(head[2]) + "</" + tag + ">");
        i += 1;
        continue;
      }
      if (listLevel(line) >= 0) {
        var items = [];
        while (i < lines.length && listLevel(lines[i]) >= 0) {
          var lm = lines[i].match(/^((?:  )*)[-*] (.+)$/);
          items.push({ level: lm[1].length / 2, text: lm[2] });
          i += 1;
        }
        function renderList(start, minLevel) {
          var html = "<ul>";
          var n = start;
          while (n < items.length && items[n].level >= minLevel) {
            if (items[n].level > minLevel) break;
            html += "<li>" + inlineMd(items[n].text);
            n += 1;
            if (n < items.length && items[n].level > minLevel) {
              var nested = renderList(n, minLevel + 1);
              html += nested.html;
              n = nested.next;
            }
            html += "</li>";
          }
          html += "</ul>";
          return { html: html, next: n };
        }
        out.push(renderList(0, items[0].level).html);
        continue;
      }
      var para = [line];
      i += 1;
      while (i < lines.length && lines[i].trim() && listLevel(lines[i]) < 0 && !/^(#{1,4}) /.test(lines[i]) && !/^---+$/.test(lines[i].trim())) {
        para.push(lines[i]);
        i += 1;
      }
      flushPara(para);
    }
    return out.join("\n");
  }

  function stripChrome(md) {
    var text = String(md || "").replace(/\r\n/g, "\n");
    text = text.replace(/<p align="center">[\s\S]*?<\/p>\s*/gi, "");
    var cut = text.search(/\n### Sources\n/);
    if (cut >= 0) text = text.slice(0, cut);
    return text.replace(/^\s+|\s+$/g, "") + "\n";
  }

  function splitNotes(md) {
    var text = stripChrome(md);
    var parts = text.split(/^## /m);
    var current = "";
    var shipped = [];
    parts.forEach(function (part) {
      if (!part.trim()) return;
      var nl = part.indexOf("\n");
      var title = (nl < 0 ? part : part.slice(0, nl)).trim();
      var body = (nl < 0 ? "" : part.slice(nl + 1)).replace(/^\s+|\s+$/g, "");
      if (title.toLowerCase() === "current") current = body;
      else if (title.charAt(0) === "R") shipped.push({ title: title, body: body });
    });
    return { current: current, shipped: shipped };
  }

  function changelogBody(md) {
    return String(md || "")
      .replace(/^# OneWoW Suite Changelog\s*/i, "")
      .replace(/^\s+|\s+$/g, "");
  }

  function isDraftOnly(md) {
    var text = String(md || "")
      .replace(/\*\*Status\*\*\s*:\s*Draft/gi, "")
      .replace(/^[-*]\s*/gm, "")
      .replace(/<[^>]+>/g, "")
      .replace(/\s+/g, " ")
      .trim();
    return !text;
  }

  function excerptMd(md, moreLink) {
    var text = String(md || "").replace(/^\s+|\s+$/g, "");
    if (!text) return "";
    var parts = text.split(/\n---\n/);
    var excerpt = parts.slice(0, 2).join("");
    if (parts.length > 2 && moreLink) excerpt += "\n\n[Read the full changelog](" + moreLink + ")\n";
    return excerpt;
  }

  function parseTocVersion(toc) {
    var m = String(toc || "").match(/^## Version:\s*(\S+)/m);
    return m ? m[1] : "";
  }

  function zipStamp(rel, fileName) {
    var asset = zipAsset(rel, fileName);
    var iso = "";
    var size = "";
    if (asset) {
      iso = asset.updated_at || asset.created_at || "";
      if (typeof asset.size === "number" && asset.size > 0) {
        size = (asset.size / (1024 * 1024)).toFixed(1) + " MB";
      }
    }
    if (!iso && rel) iso = rel.published_at || rel.created_at || "";
    return { iso: iso, size: size };
  }

  function formatWhen(iso) {
    if (!iso) return "";
    var d = new Date(iso);
    if (isNaN(d.getTime())) return String(iso).replace("T", " ").replace(/\.\d+Z$/, " UTC");
    var lang = document.documentElement.getAttribute("lang") || "en";
    return d.toLocaleString(lang, {
      year: "numeric",
      month: "short",
      day: "numeric",
      hour: "2-digit",
      minute: "2-digit",
      timeZoneName: "short",
    });
  }

  function formatMeta(rel, fileName) {
    if (!rel) return "";
    var info = zipStamp(rel, fileName);
    var bits = [formatWhen(info.iso), info.size].filter(Boolean);
    return bits.length ? " (" + bits.join(", ") + ")" : "";
  }

  function fillTpl(tpl, map) {
    return String(tpl || "").replace(/\{([a-z]+)\}/g, function (_, key) {
      return map[key] != null ? map[key] : "";
    });
  }

  function setHtml(el, html) {
    if (el) el.innerHTML = html;
  }

  function archiveVersionFromPath() {
    var m = location.pathname.match(/\/changelog\/(r[\d][\d.-]*)\/(?:index\.html)?$/i);
    if (!m) return "";
    return m[1].replace(/^r/i, "R").replace(/-/g, ".");
  }

  function fixLangSwitcher() {
    var m = location.pathname.match(/\/changelog\/(r[\d][\d.-]*)\/(?:index\.html)?$/i);
    if (!m) return;
    var rel = "changelog/" + m[1].toLowerCase() + "/index.html";
    document.querySelectorAll(".lang-menu a").forEach(function (a) {
      a.href = a.href.replace(/changelog\/(?:release|r[\d][\d.-]*)\/index\.html$/, rel);
    });
  }

  function applyNotes(notes, changelog) {
    var parsed = splitNotes(notes);
    var pending = parsed.current;
    var logBody = changelogBody(changelog);
    if (isDraftOnly(pending) && logBody && !isDraftOnly(logBody)) pending = logBody;

    var latestEl = document.querySelector("[data-live=latest]");
    var pendingEl = document.querySelector("[data-live=pending]");
    var olderEl = document.querySelector("[data-live=older]");
    var excerptEl = document.querySelector("[data-live=excerpt]");

    if (latestEl && parsed.shipped.length) {
      var latest = parsed.shipped[0];
      setHtml(latestEl, mdToHtml("## " + latest.title + "\n\n" + latest.body + "\n"));
    }
    if (pendingEl) setHtml(pendingEl, mdToHtml(pending));
    if (olderEl && parsed.shipped.length > 1) {
      var older = parsed.shipped.slice(1).map(function (item) {
        return "## " + item.title + "\n\n" + item.body + "\n";
      });
      setHtml(olderEl, mdToHtml(older.join("\n")));
    }
    if (excerptEl) {
      var excerpt = "";
      if (!isDraftOnly(pending)) excerpt = excerptMd(pending, locale + "changelog/index.html");
      else if (parsed.shipped.length) {
        excerpt = "## " + parsed.shipped[0].title + "\n\n" + parsed.shipped[0].body + "\n";
      }
      setHtml(excerptEl, mdToHtml(excerpt));
    }
  }

  function zipAsset(rel, fileName) {
    if (!rel || !rel.assets) return null;
    for (var i = 0; i < rel.assets.length; i += 1) {
      if (rel.assets[i].name === fileName && rel.assets[i].browser_download_url) {
        return rel.assets[i];
      }
    }
    return null;
  }

  function applyZipButtons(currentRel, nightlyRel) {
    document.querySelectorAll("[data-live-zip]").forEach(function (el) {
      var kind = el.getAttribute("data-live-zip");
      var rel = kind === "nightly" ? nightlyRel : currentRel;
      var name = kind === "nightly" ? "OneWoW-Suite-Nightly.zip" : "OneWoW-Suite-Current.zip";
      if (rel === undefined) return;
      if (rel === null) return;
      var asset = zipAsset(rel, name);
      if (asset) {
        el.href = asset.browser_download_url;
        el.hidden = false;
      } else {
        el.hidden = true;
      }
    });
  }

  function applyWhen(currentRel, nightlyRel) {
    document.querySelectorAll("[data-live=dl-when]").forEach(function (el) {
      var kind = el.getAttribute("data-live-kind");
      var name = kind === "nightly" ? "OneWoW-Suite-Nightly.zip" : "OneWoW-Suite-Current.zip";
      var rel = kind === "nightly" ? nightlyRel : currentRel;
      if (rel === undefined) return;
      var when = rel ? formatWhen(zipStamp(rel, name).iso) : "";
      el.textContent = when;
    });
  }

  function zipVersionOf(rel) {
    var m = rel && rel.body ? String(rel.body).match(/TOC version:\s*`([^`]+)`/i) : null;
    return m ? m[1].trim() : "";
  }

  function applyVersion(toc, currentRel, nightlyRel) {
    var version = parseTocVersion(toc);
    var currentMeta = formatMeta(currentRel, "OneWoW-Suite-Current.zip");
    var nightlyMeta = formatMeta(nightlyRel, "OneWoW-Suite-Nightly.zip");
    document.querySelectorAll("[data-live=version]").forEach(function (el) {
      var tpl = el.getAttribute("data-live-tpl");
      if (tpl && version) el.textContent = fillTpl(tpl, { version: version });
    });
    // The current-release card shows the version of the zip it offers (release body
    // "TOC version"), not the version on main, so the label matches the download.
    var zipVersion = zipVersionOf(currentRel) || version;
    document.querySelectorAll("[data-live=dl-current]").forEach(function (el) {
      var tpl = el.getAttribute("data-live-tpl");
      if (tpl && zipVersion) el.textContent = fillTpl(tpl, { version: zipVersion, meta: currentMeta });
    });
    document.querySelectorAll("[data-live=dl-nightly]").forEach(function (el) {
      var tpl = el.getAttribute("data-live-tpl");
      if (tpl) el.textContent = fillTpl(tpl, { meta: nightlyMeta });
    });
    applyZipButtons(currentRel, nightlyRel);
    applyWhen(currentRel, nightlyRel);
  }

  function applyArchive(md, version) {
    var title = document.querySelector("[data-live=archive-title]");
    var body = document.querySelector("[data-live=archive-body]");
    if (title && version) title.textContent = version;
    if (body) setHtml(body, mdToHtml(stripChrome(md)));
  }

  function showArchiveError() {
    var body = document.querySelector("[data-live=archive-body]");
    if (body && liveError) setHtml(body, "<p class=\"muted\">" + escapeHtml(liveError) + "</p>");
  }

  function loadLive() {
    var needsNotes = !!document.querySelector("[data-live=latest], [data-live=pending], [data-live=older], [data-live=excerpt]");
    var needsLog = !!document.querySelector("[data-live=excerpt], [data-live=pending]");
    var needsToc = !!document.querySelector("[data-live=version], [data-live=dl-current]");
    var wantsCurrent = !!document.querySelector("[data-live=dl-current], [data-live-zip=current], [data-live-kind=current]");
    var wantsNightly = !!document.querySelector("[data-live=dl-nightly], [data-live-zip=nightly], [data-live-kind=nightly]");
    var archiveVer = document.querySelector("[data-live=archive-body]") ? archiveVersionFromPath() : "";
    if (!needsNotes && !needsLog && !needsToc && !wantsCurrent && !wantsNightly && !archiveVer) return;

    fixLangSwitcher();

    var cached = cacheGet() || {};
    var jobs = [];
    var archiveFailed = false;

    function remember(key, value) {
      cached[key] = value;
    }

    if (needsNotes && !cached.notes) {
      jobs.push(
        fetchText(RAW + "wiki/Release-Notes.md")
          .then(function (text) { remember("notes", text); })
          .catch(function () {})
      );
    }
    if (needsLog && !cached.changelog) {
      jobs.push(
        fetchText(RAW + "CHANGELOG.md")
          .then(function (text) { remember("changelog", text); })
          .catch(function () {})
      );
    }
    if (needsToc && !cached.toc) {
      jobs.push(
        fetchText(RAW + "OneWoW/OneWoW.toc")
          .then(function (text) { remember("toc", text); })
          .catch(function () {})
      );
    }
    if (wantsCurrent && cached.currentRel === undefined) {
      jobs.push(
        fetchText(API + "/releases/tags/current-release", "application/vnd.github+json")
          .then(function (text) { remember("currentRel", JSON.parse(text)); })
          .catch(function () { remember("currentRel", null); })
      );
    }
    if (wantsNightly && cached.nightlyRel === undefined) {
      jobs.push(
        fetchText(API + "/releases/tags/nightly", "application/vnd.github+json")
          .then(function (text) { remember("nightlyRel", JSON.parse(text)); })
          .catch(function () { remember("nightlyRel", null); })
      );
    }
    if (archiveVer && !cached["archive:" + archiveVer]) {
      jobs.push(
        fetchText(RAW + "wiki/Release-Notes-" + archiveVer + ".md")
          .then(function (text) { remember("archive:" + archiveVer, text); })
          .catch(function () { archiveFailed = true; })
      );
    }

    Promise.all(jobs).then(function () {
      cacheSet(cached);
      if ((needsNotes || needsLog) && cached.notes) applyNotes(cached.notes, cached.changelog || "");
      if (cached.toc) applyVersion(cached.toc, cached.currentRel, cached.nightlyRel);
      else {
        applyZipButtons(cached.currentRel, cached.nightlyRel);
        applyWhen(cached.currentRel, cached.nightlyRel);
      }
      if (archiveVer && cached["archive:" + archiveVer]) applyArchive(cached["archive:" + archiveVer], archiveVer);
      else if (archiveVer && archiveFailed) showArchiveError();
    });
  }

  loadLive();
})();
