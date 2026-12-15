(() => {
  "use strict";
  const data = JSON.parse(document.getElementById("formalization-data").textContent);
  const zh = document.documentElement.lang === "zh-CN";
  const t = (cn, en) => zh ? cn : en;
  const $ = id => document.getElementById(id);
  const el = (tag, text, parent) => {
    const out = document.createElement(tag);
    if (text != null) out.textContent = text;
    if (parent) parent.append(out);
    return out;
  };
  const button = (label, parent, click) => {
    const out = el("button", label, parent);
    out.type = "button";
    out.addEventListener("click", click);
    return out;
  };
  const blob = "https://github.com/lean-cn-law/lean-cn-law/blob/";
  const link = (text, path, parent) => {
    const out = el("a", text, parent);
    out.href = blob + data.sourceRef + "/" + path.split("/").map(encodeURIComponent).join("/");
    return out;
  };
  const models = $("model"), statute = $("statute"), select = $("provision");
  const describe = name => ({
    OrgType: t("机构类型", "organization type"), OrgId: t("机构标识", "organization identity"),
    TerritoryRecord: t("辖区记录", "territory record"), TerritoryId: t("辖区标识", "territory identity"),
    OrgRecord: t("机构记录", "organization record"), Day: t("日期", "date"), Level: t("层级", "level"),
    Unit: t("行政区划单位", "administrative division"), Organ: t("机关类别", "organ category"),
    Action: t("动作", "action"), FactStatus: t("成立／否定／未定", "established / negated / undetermined"),
    Nat: t("自然数", "natural number"), Bool: t("真／假", "true / false"), Prop: t("命题", "proposition")
  })[name] || name;
  function describeType(raw) {
    return raw.replace(/\b(?:[A-Za-z_]\w*\.)+([A-Za-z_]\w*)\b/g, (_, short) => describe(short))
      .replace(/\b(List|Option|Bool|Nat|Prop)\b/g, name => name === "List" ? t("列表，每项为", "list of") :
        name === "Option" ? t("可空", "optional") : describe(name));
  }
  function splitArrow(raw) {
    const result = []; let depth = 0, start = 0;
    for (let i = 0; i < raw.length; ++i) {
      if ("([{".includes(raw[i])) depth++;
      if (")]}".includes(raw[i])) depth--;
      if (raw[i] === "→" && depth === 0) { result.push(raw.slice(start, i).trim()); start = i + 1; }
    }
    return [...result, raw.slice(start).trim()];
  }
  function pair(parent, key, val) {
    if (!val) return;
    el("dt", key, parent); el("dd", val, parent);
  }
  function readingCard(r, parent) {
    const types = splitArrow(r.type || "");
    const result = types.at(-1);
    const dl = el("dl", null, parent);
    const category = types.length > 1 ? (result.endsWith(".FactStatus") ? t("判定函数", "Decision function") : t("函数", "Function")) :
      result.startsWith("List") ? t("列表", "List") :
        result === "Prop" ? t("命题", "Proposition") : t("值", "Value");
    pair(dl, t("Lean 类别", "Lean category"), category);
    if (types.length > 1) {
      pair(dl, t("输入", "Inputs"), types.slice(0,-1).map(describeType).join("；"));
      pair(dl, t("返回", "Returns"), describeType(result));
    } else pair(dl, t("数据", "Data"), describeType(result));
    pair(dl, t("法律含义", "Legal meaning"), r.conclusion);
    pair(dl, t("适用范围", "Scope"), r.scopeNote);
    const reveal = el("details", null, parent);
    el("summary", t("查看 Lean", "Show Lean"), reveal);
    el("pre", [r.declaration, r.type, r.expectedExpression].filter(Boolean).join("\n\n"), reveal);
    link(t("完整 Lean 源码", "Full Lean source"), r.module.replaceAll(".", "/") + ".lean", reveal);
  }
  function show(group, entries, pressed, move = false) {
    for (const node of statute.querySelectorAll(".fr-term")) node.setAttribute("aria-pressed", String(node === pressed));
    models.replaceChildren();
    if (!entries.length) {
      el("h2", t("法律模型", "Legal model"), models);
      el("p", t("点击原文中标记的术语查看实际映射。", "Select a marked term to view its model mapping."), models);
      return;
    }
    const location = group.location;
    el("h2", entries[0].span.term, models);
    for (const { span, reading } of entries) {
      const card = el("article", null, models);
      const dl = el("dl", null, card);
      pair(dl, t("出处", "Source"), t("第", "Article ") + location.article +
        t("条，第", ", paragraph ") + span.paragraph + t("款 · ", " · ") + location.edition);
      pair(dl, t("原文位置", "Character range"), (span.start + 1) + "–" + span.end);
      pair(dl, t("映射声明", "Mapping declaration"), span.mapping);
      pair(dl, t("词项定位依据", "Term location evidence"), span.subjectProjection);
      el("h3", t("映射值", "Mapped values"), card);
      const ul = el("ul", null, card);
      for (const v of span.values) el("code", v, el("li", null, ul));
      readingCard(reading, card);
    }
    if (move && matchMedia("(max-width: 780px)").matches) models.scrollIntoView({block:"nearest"});
  }
  function render() {
    const g = data.groups[Number(select.value || 0)];
    statute.replaceChildren();
    if (!g) { models.replaceChildren(); return; }
    const l = g.location;
    el("h2", t("第", "Article ") + l.article + t("条", ""), statute);
    if (!g.source) {
      el("p", t("该版本暂无经校验原文。", "No verified source text for this edition."), statute);
    } else {
      link(t("固定版原文", "Pinned source"), g.source.file, statute);
      for (const p of g.source.paragraphs) {
        const chars = [...p.text], line = el("p", null, statute);
        line.className = "fr-text";
        const terms = new Map();
        for (const reading of g.readings) for (const span of reading.anchors) {
          if (span.paragraph !== p.number || chars.slice(span.start, span.end).join("") !== span.term) continue;
          const key = span.start + ":" + span.end;
          if (!terms.has(key)) terms.set(key, []);
          terms.get(key).push({span, reading});
        }
        const byLength = [...terms.values()].sort((a,b) =>
          (a[0].span.end-a[0].span.start) - (b[0].span.end-b[0].span.start) || a[0].span.start-b[0].span.start);
        const inline = [], overlaps = [];
        for (const entries of byLength) {
          const {start, end} = entries[0].span;
          if (inline.some(g => g[0].span.start < end && start < g[0].span.end)) overlaps.push(entries);
          else inline.push(entries);
        }
        inline.sort((a,b) => a[0].span.start-b[0].span.start);
        let pos = 0;
        for (const entries of inline) {
          const {start, end, term} = entries[0].span;
          line.append(document.createTextNode(chars.slice(pos,start).join("")));
          const marker = button(term, line, () => show(g, entries, marker, true));
          marker.className = "fr-term"; marker.setAttribute("aria-pressed", "false");
          pos = end;
        }
        line.append(document.createTextNode(chars.slice(pos).join("")));
        if (overlaps.length) {
          const details = el("details", null, statute);
          el("summary", t("重叠术语", "Overlapping mapped terms"), details);
          for (const entries of overlaps) {
            const s = entries[0].span;
            button(s.term + " (" + (s.start + 1) + "–" + s.end + ")", details, () => show(g, entries, null, true));
          }
        }
      }
    }
    const unmarked = g.readings.filter(r => !r.anchors.length);
    if (unmarked.length) {
      const extra = el("details", null, statute);
      el("summary", t("无独立术语选区的读法", "Readings without their own term span") + " (" + unmarked.length + ")", extra);
      for (const r of unmarked) readingCard(r, el("article", null, extra));
    }
    show(g, [], null);
  }
  const hasNorm = data.conclusionsStatus === "verified-artifact";
  $("review-scope").textContent = hasNorm ? t("含生成的 NormVerify 证据。", "Includes generated NormVerify evidence.") :
    t("限于所列模块；未载入 NormVerify 结论。", "Limited to the listed modules; NormVerify conclusions are not loaded.");
  for (const [i,g] of data.groups.entries()) {
    const l = g.location;
    const name = l.law === "cn_01_001" ? t("宪法", "Constitution") : l.law;
    el("option", name + " · " + l.article + (l.suffix ? "-" + l.suffix : "") + " · " + l.edition, select).value = String(i);
  }
  select.addEventListener("change", render);
  const first = data.groups.findIndex(g => g.readings.some(r => r.anchors.length));
  if (first >= 0) select.value = String(first);
  render();
})();
