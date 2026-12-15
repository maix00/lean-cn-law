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
    if (r.norm) {
      const n=r.norm, f=n.fields;
      el("h3",t("Norm 抽取记录","Stored Norm record"),parent);
      const dl=el("dl",null,parent);
      pair(dl,t("抽取位置","Extraction location"),n.law+" · "+n.edition+" · "+n.location.article+" · "+n.location.paragraph);
      pair(dl,t("读取状态","Read status"),n.read?t("已读","Read"):t("未读：不能当成已核实","Unread: not verified"));
      for(const [key,label] of Object.entries({kind:t("模态","Modality"),who:t("主体","Actor"),
        what:t("规范内容","Rule text"),cond:t("前提","Conditions"),exc:t("例外","Exceptions"),
        when:t("时间","Time"),amt:t("数量","Quantity"),scope:t("范围","Scope"),quote:t("抽取时保存的引句","Stored quotation")})){
        const v=f[key];pair(dl,label,Array.isArray(v)?v.join("；"):v);
      }
      pair(dl,t("引用","References"),f.refs.map(x=>[x.law,x.article,x.paragraph].join(" / ")).join("；"));
      link(t("Norm 源码","Norm source"),r.module.replaceAll(".","/")+".lean",parent);
      return;
    }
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
    const source = r.source;
    pair(dl,t("法源版本","Source edition"),source?.edition);
    if (r.modelReview?.category==="unverified-quotation") {
      el("dt",t("模型自带引文（未核独立原文）","Compiled quotation (not independently checked)"),dl);
      el("blockquote",source?.quotation,el("dd",null,dl));
    }
    const methods={literal:t("文义","Textual"),systematic:t("体系","Systematic"),
      purposive:t("目的","Purposive"),historical:t("历史","Historical"),constitutional:t("宪法","Constitutional")};
    const roles={relatedProvision:t("关联条文","Related provision"),companionNorm:t("配套规范","Companion norm"),
      authoritativeInterpretation:t("有权解释","Authoritative interpretation"),historicalText:t("历史文本","Historical text")};
    if (r.methods?.length || r.assumptions?.length || r.externalFacts?.length || r.supportingDetails?.length) {
      const why=el("details",null,parent);
      el("summary",t("解释方法与依据","Methods and sources"),why);
      const expl=el("dl",null,why);
      pair(expl,t("解释方法","Methods"),(r.methods||[]).map(x=>methods[x]||x).join(" · "));
      for (const [name,list] of [[t("建模假设","Model assumptions"),r.assumptions],
          [t("须另认定的事实","Facts requiring separate determination"),r.externalFacts]]) {
        if (!list?.length) continue;
        el("dt",name,expl); const ul=el("ul",null,el("dd",null,expl));
        for (const fact of list) el("li",fact,ul);
      }
      for (const basis of r.supportingDetails||[]) {
        const b=basis.source;
        el("dt",[roles[basis.role]||basis.role,b.law,b.edition,b.article,b.paragraph].filter(Boolean).join(" · "),expl);
        const dd=el("dd",null,expl); if (basis.scopeNote) el("p",basis.scopeNote,dd);
        if (b.quotation) el("blockquote",b.quotation,dd);
      }
    }
    const reveal = el("details", null, parent);
    el("summary", t("查看 Lean", "Show Lean"), reveal);
    el("pre", [r.declaration, r.type, r.expectedExpression].filter(Boolean).join("\n\n"), reveal);
    link(t("完整 Lean 源码", "Full Lean source"), r.module.replaceAll(".", "/") + ".lean", reveal);
  }
  const localRecords = new Map();
  // These are reviewer judgments, not an automated NormVerify result.
  const decisions = {
    matched: [t("模型与原文相符","Model matches source"),"yes"],
    mismatch: [t("模型与原文不符","Model differs from source"),"no"],
    interpretationNeeded: [t("需要解释复核","Interpretation needs review"),"depends"],
    evidenceInsufficient: [t("证据不足","Insufficient evidence"),"unknown"],
  };
  const labels=Object.fromEntries(Object.values(decisions).map(([label, t01])=>[t01,label]));
  const issueLabels={
    "semantics.definite-omission":t("Semantics 遗漏法条成分","Statutory component omitted by Semantics"),
    "source.heading-in-article-body":t("原文解析：外部标题进入正文","Source parsing: heading entered article body"),
    "norm.record-diagnostic":t("Norm 抽取差异","Norm extraction difference"),
    "alignment.unresolved-mapping":t("模型与原文关联待核","Source-to-model binding requires review"),
    "alignment.model-without-coverage-row":t("模型没有对应 Norm 覆盖行","No Norm coverage row for model"),
    "coverage.evidence-not-established":t("覆盖证据未建立","Coverage evidence not established"),
    "coverage.unchecked-norm-record":t("Norm 记录未经对照","Unchecked Norm record"),
    "coverage.unmapped-source":t("原文片段未映射","Source span without a mapping"),
    "coverage.unverified-span":t("选区证据未核实","Unverified span"),
    "alignment.ambiguous-source":t("原文选区不唯一","Ambiguous source span"),
    "review.approved-deferral":t("已有批准的暂缓记录","Existing approved deferral"),
  };
  const toT01=({decision, issueType, layer, reportField, modelDeclaration, objectKind, selectedAnchor, selectedPointId, ...r})=>r;
  const toNative=({schema, assessment, ...r})=>({...r,schema:"cnlaw-formalization-review/1"});
  function download(name, value, mime) {
    const url = URL.createObjectURL(new Blob([value], {type:mime}));
    const a = el("a", null, document.body); a.href = url; a.download = name;
    a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(url), 1000);
  }
  function exportPacket(group, only=null) {
    const questions = (group.reviewQuestions || []).filter(q => !only || q.manifest.id === only.q);
    const packets = questions.map(q => {
      const points = q.manifest.points.filter(p => !only || p.id === only.point);
      const ids = new Set(points.map(p => p.id));
      return {
        question: {...q.question, group:"premises", choices:labels},
        data: {edition:q.manifest.edition, groups:[[q.question],[],[],[]]},
        sourceKind:q.sourceKind,
        manifest: {...q.manifest, points},
        records: (localRecords.get(q.manifest.id)||[]).filter(r=>ids.has(r.point_id)).map(toT01),
        formalizationReviews:(localRecords.get(q.manifest.id)||[]).filter(r=>ids.has(r.point_id)).map(toNative),
      };
    });
    const name = only ? "point-"+only.point : ["article",group.location.article,group.location.edition].join("-");
    download(name+".json",JSON.stringify({schema:"formalization-review-export/1",demo:true,
      source:group.location,
      status:packets.some(p=>p.sourceKind==="independently-pinned") ? "source-anchored" :
        packets.length ? "compiled-quotation-only" : "missing-verified-anchored-question",
      formalizations:group.readings.filter(r=>!only ||
        r.modelReview?.pointId===only.point || r.anchors.some(a=>a.pointId===only.point)),
      normObjects:(group.norms||[]).filter(r=>!only || r.modelReview?.pointId===only.point).map(r=>r.norm),
      readingsWithoutQuestion:group.readings.filter(r=>!r.modelReview && !r.anchors.length)
        .map(r=>({declaration:r.declaration,source:r.source,conclusion:r.conclusion})),
      packets},null,2),"application/json");
  }
  function reviewEditor(group, span, card, reading) {
    const q = (group.reviewQuestions || []).find(x => x.paragraph === span.paragraph);
    const target=reading?.modelReview || span;
    const point = q?.manifest.points.find(p => p.id === target.pointId);
    if (!point) return;
    const right=$("formalization-editor");
    const panel = el("details", null, right ? null : card);
    el("summary", t("我的复核", "My review"), panel);
    el("p", point.prompt, panel);
    if (q.sourceKind==="compiled-quotation")
      el("p",t("仅有库内编译引文；请另核独立原文，不能据此确认原文一致。",
        "Only the compiled quotation is available. Check an independent source before confirming fidelity."),panel);
    pair(el("dl",null,panel),reading?.norm?t("审核 Norm 记录","Norm under review"):t("审核模型","Model under review"),reading?.declaration);
    if (target !== span) el("p",t("选区：","Selected text: ")+span.term,panel);
    const history=el("details",null,panel);
    el("summary",t("本模型的复核记录","Review history for this model"),history);
    const past=el("ol",null,history);
    const renderHistory=()=>{
      past.replaceChildren();
      const revisions=(localRecords.get(q.manifest.id)||[]).filter(r=>r.point_id===point.id);
      if (!revisions.length) el("li",t("暂无已保存意见。","No saved reviews."),past);
      for (const row of revisions) {
        const item=el("li",row.actor+" · "+t("修订 ","Revision ")+row.revision+" · "+
          (decisions[row.decision]?.[0]||row.decision),past);
        el("p",row.reason,item);
        if (row.issueType) el("small",issueLabels[row.issueType]||row.issueType,item);
        if (row.selectedAnchor?.quote) el("p",t("选区：","Selected text: ")+row.selectedAnchor.quote,item);
      }
    };
    renderHistory();
    const controls = el("form", null, panel);
    const field = (label, tag) => el(tag, null, el("label", label, controls));
    const user = field(t("复核人标识", "Reviewer ID"), "input");
    user.required=true; user.pattern="[A-Za-z0-9][A-Za-z0-9._-]{0,63}"; user.maxLength=64;
    const verdict = field(t("对照判断", "Formalization assessment"), "select");
    verdict.name="decision"; verdict.required=true;
    el("option",t("请选择", "Choose"),verdict).value="";
    for (const [k,[v]] of Object.entries(decisions)) el("option",v,verdict).value=k;
    const issue = field(t("问题类型", "Issue type"), "select");
    issue.name="issueType";
    el("option",t("不选问题类型", "No issue type selected"),issue).value="";
    for (const x of data.reviewIssueTypes||[]) el("option",issueLabels[x.kind]||x.kind,issue).value=x.kind;
    const noPreset=t("没有合适类型时，注明理由，不强行归类。","If no existing type fits, explain why without forcing a classification.");
    el("small",noPreset,controls);
    const reason = field(t("理由", "Reason"), "textarea"); reason.required=true;
    const sources = field(t("依据（每行一项）", "Sources (one per line)"), "textarea");
    const save=el("button",t("保存本轮意见","Save assessment"),controls); save.type="submit";
    const note=el("p","",panel); note.setAttribute("role","status");
    controls.addEventListener("submit", e => {
      e.preventDefault();
      const refs=sources.value.split(/\n/).map(x=>x.trim()).filter(Boolean);
      if (!reason.value.trim() || (!refs.length && verdict.value!=="evidenceInsufficient")) {
        note.textContent=t("请填写理由；不是「材料不足」时还须填写依据。","Enter a reason; assessments other than insufficient evidence also need sources."); return;
      }
      const m=q.manifest, rows=localRecords.get(m.id)||[];
      const pkey=q.pointKeys[point.id];
      const revision=1+rows.filter(r=>r.actor===user.value && r.point_key===pkey).length;
      const problem=(data.reviewIssueTypes||[]).find(x=>x.kind===issue.value);
      rows.push({schema:"review-point-record/1",demo:true,id:m.id,key:m.key,edition:m.edition,
        point_id:point.id,point_key:pkey,actor:user.value,kind:"human",round:1,revision,
        decision:verdict.value,assessment:decisions[verdict.value][1],issueType:problem?.kind||null,
        layer:problem?.layer||null,reportField:problem?.reportField||null,
        modelDeclaration:reading?.declaration||span.mapping,objectKind:reading?.norm?"norm":"semantics",selectedPointId:span.pointId,
        selectedAnchor:{field:"quote",start:span.start,quote:span.term},
        reason:reason.value.trim(),sources:refs});
      localRecords.set(m.id, rows);
      markLocalDisagreements(group);
      renderHistory();
      note.textContent=t("已暂存在本页，可导出；没有发送。","Saved in this page. You can export it; nothing was sent.");
    });
    button(t("导出这一争点","Export this point"),panel,()=>exportPacket(group,{q:q.manifest.id,point:point.id}));
    button(t("下载争点清单","Download points"),panel,()=>download("points.json",JSON.stringify(q.manifest,null,2),"application/json"));
    if (right) {
      button(reading?.norm?t("复核此 Norm","Review this Norm"):t("复核此模型","Review this model"),card,()=>{
        right.replaceChildren(el("h2",t("我的复核","My review")));
        right.append(panel);
        panel.open=true;
        const dialog=$("cr-editor");
        if (!dialog.open) {
          if (matchMedia("(min-width: 1200px)").matches) dialog.open=true;
          else dialog.showModal();
        }
        right.querySelector("input")?.focus();
      });
    }
    button(t("下载题目","Download question"),panel,()=>
      download("questions.jsonl",JSON.stringify({ ...q.question, group:"premises", choices:labels })+"\n","application/x-ndjson"));
    button(t("下载校验材料","Download validation data"),panel,()=>
      download("review-data.json",JSON.stringify({edition:q.manifest.edition, groups:[[q.question],[],[],[]]},null,2),"application/json"));
    button(t("导出本题意见","Export assessment"),panel,()=>{
      const rows=localRecords.get(q.manifest.id)||[];
      if (!rows.length) { note.textContent=t("尚无已保存意见。","No saved assessment yet."); return; }
      download("records.jsonl",rows.map(r=>JSON.stringify(toT01(r))).join("\n")+"\n","application/x-ndjson");
    });
  }
  function markLocalDisagreements(group) {
    const disputed = new Set();
    for (const q of group.reviewQuestions || []) {
      const latest = new Map();
      for (const row of localRecords.get(q.manifest.id) || [])
        latest.set(row.actor + ":" + row.point_id, row);
      for (const row of latest.values()) if (row.decision==="mismatch") disputed.add(row.selectedPointId || row.point_id);
    }
    for (const node of statute.querySelectorAll("[data-points]")) {
      const flag=(node.dataset.points||"").split(" ").some(p=>disputed.has(p));
      node.classList.toggle("fr-disputed",flag);
      const message=t("本页有异议，未提交","Unsubmitted objection in this page");
      if (flag) {node.title=message; node.setAttribute("aria-label",node.textContent+" · "+message);}
      else {node.removeAttribute("title"); node.removeAttribute("aria-label");}
    }
  }
  function show(group, entries, pressed, move = false, visibleText="") {
    for (const node of statute.querySelectorAll(".fr-term")) node.setAttribute("aria-pressed", String(node === pressed));
    models.replaceChildren();
    if (!entries.length) {
      el("h2", t("法律模型", "Legal model"), models);
      el("p", t("点击原文中标记的术语查看实际映射。", "Select a marked term to view its model mapping."), models);
      return;
    }
    const location = group.location;
    el("h2",visibleText || entries[0].span.term,models);
    for (const { span, reading } of entries) {
      const card = el("article", null, models);
      card.dataset.declaration=reading.declaration;
      const dl = el("dl", null, card);
      pair(dl, t("出处", "Source"), t("第", "Article ") + location.article +
        t("条，第", ", paragraph ") + span.paragraph + t("款 · ", " · ") + location.edition);
      pair(dl, t("原文位置", "Character range"), (span.start + 1) + "–" + span.end);
      const categories={organization:t("组织","Organization"),action:t("动作","Action"),manner:t("方式限定词","Manner modifier")};
      pair(dl, t("词项类别", "Term category"), categories[span.category] || t("模型中的映射项","Mapped model entry"));
      pair(dl, t("登记名称", "Registered name"), span.registeredTerm);
      pair(dl, t("映射声明", "Mapping declaration"), span.mapping);
      if (span.category==="whole-model" || span.category==="norm-record") pair(dl,t("原文绑定层级","Source binding level"),
        t("整句引文，不表示词项逐一核对","Whole quotation, not a term-by-term check"));
      pair(dl, t("词项定位依据", "Term location evidence"), span.subjectProjection);
      el("h3", t("映射值", "Mapped values"), card);
      const ul = el("ul", null, card);
      for (const v of span.values) el("code", v, el("li", null, ul));
      readingCard(reading, card);
      reviewEditor(group, span, card, reading);
    }
    if (move && matchMedia("(max-width: 780px)").matches) models.scrollIntoView({block:"nearest"});
  }
  function render() {
    const g = data.groups[Number(select.value || 0)];
    statute.replaceChildren();
    for (const b of $("question-list").querySelectorAll("button")) b.setAttribute("aria-current",String(b.dataset.index===select.value));
    if (!g) { models.replaceChildren(); return; }
    const l = g.location;
    const heading = el("div",null,statute);
    heading.className="fr-section-head";
    el("h2", t("第", "Article ") + l.article + t("条", ""), heading);
    button(t("导出本条","Export this article"),heading,()=>exportPacket(g));
    el("p", t("彩色为词项映射，浅灰为整句绑定，橙色为尚未提交的异议。点任一处可查看所有对应模型。",
      "Colored terms have specific mappings; light gray marks whole-quotation links; orange marks unsent objections. Select any location to see all linked models."),statute).className="fr-legend";
    if (!g.source) {
      el("p", t("该版本暂无经校验原文。", "No verified source text for this edition."), statute);
    } else {
      if (g.source.url) {
        const original=el("a",t("固定版原文","Pinned source"),statute);
        original.href=g.source.url;
      } else link(t("固定版原文", "Pinned source"), g.source.file, statute);
      for (const p of g.source.paragraphs) {
        const chars = [...p.text], line = el("p", null, statute);
        line.className = "fr-text";
        const terms = [];
        for (const reading of [...g.readings,...(g.norms||[])]) {
          for (const span of [...reading.anchors, ...(reading.modelReview ? [reading.modelReview] : [])]) {
            if (span.paragraph !== p.number || chars.slice(span.start, span.end).join("") !== span.term) continue;
            terms.push({span,reading});
          }
        }
        const cuts=[...new Set([0,chars.length,...terms.flatMap(e=>[e.span.start,e.span.end])])].sort((a,b)=>a-b);
        for(let i=0;i+1<cuts.length;i++){
          const start=cuts[i],end=cuts[i+1],term=chars.slice(start,end).join("");
          const entries=terms.filter(e=>e.span.start<=start && e.span.end>=end).sort((a,b)=>
            Number(["whole-model","norm-record"].includes(a.span.category))-Number(["whole-model","norm-record"].includes(b.span.category)) ||
            (a.span.end-a.span.start)-(b.span.end-b.span.start));
          if (!entries.length) {line.append(document.createTextNode(term)); continue;}
          const marker=button(term,line,()=>show(g,entries,marker,true,term));
          marker.dataset.points=entries.map(x=>x.span.pointId||"").join(" ");
          // A whole-quotation link is deliberately weaker than a typed term.
          const typed=entries.find(x=>["organization","action","manner"].includes(x.span.category));
          if (typed) marker.dataset.kind=typed.span.category;
          else if (entries.every(x=>["whole-model","norm-record"].includes(x.span.category))) marker.dataset.kind="whole-model";
          marker.dataset.modelCount=String(new Set(entries.map(x=>x.reading.declaration)).size);
          marker.className="fr-term";marker.setAttribute("aria-pressed","false");
        }
      }
    }
    const unmarked = g.readings.filter(r => !r.anchors.length);
    if (unmarked.length) {
      const extra = el("details", null, statute);
      el("summary", t("其他法律模型", "Other legal models") + " (" + unmarked.length + ")", extra);
      for (const r of unmarked) {
        const card=el("article",null,extra);
        readingCard(r,card);
        if (r.modelReview) reviewEditor(g,r.modelReview,card,r);
        else el("p",t("未能在固定版本中唯一核对引文，暂不生成题包。","The quotation could not be located uniquely in the pinned edition; no question was generated."),card);
      }
    }
    const normObjects=g.norms||[];
    const norms=el("details",null,statute);
    el("summary",t("本条 Norm 记录","Stored Norm records for this article")+" ("+normObjects.length+")",norms);
    if (!normObjects.length) el("p",t("没有载入该版登记的 Norm；不能从模型推补。","No registered Norm for this edition was loaded; none was inferred from models."),norms);
    for (const r of normObjects) {
      const card=el("article",null,norms);
      readingCard(r,card);
      if (r.modelReview) reviewEditor(g,r.modelReview,card,r);
      else el("p",t("该抽取记录尚无可唯一核对的原文位置。","This record has no uniquely verified original span."),card);
    }
    markLocalDisagreements(g);
    show(g, [], null);
  }
  const hasNorm = data.conclusionsStatus === "verified-artifact";
  $("review-scope").textContent = hasNorm ? t("含生成的 NormVerify 证据。", "Includes generated NormVerify evidence.") :
    t("本页只标记有模型证据的词项；未标记不等于未建模。复核题包是草稿，意见不会提交到正式队列。", "Only terms linked to model evidence are marked; unmarked text may still be modeled. Draft reviews are not sent to the official queue.");
  const indexLaws=new Map();
  for (const [i,g] of data.groups.entries()) {
    const l = g.location;
    const name = l.law === "cn_01_001" ? t("宪法", "Constitution") : (g.lawTitle||l.law);
    const label=name + " · " + l.article + (l.suffix ? "-" + l.suffix : "") + " · " + l.edition;
    el("option",label,select).value=String(i);
    if (!indexLaws.has(l.law)) {
      const law=el("details",null,$("question-list")); law.open=true; el("summary",name,law);
      indexLaws.set(l.law,{law,editions:new Map()});
    }
    const {law,editions}=indexLaws.get(l.law);
    if (!editions.has(l.edition)) {
      const ed=el("details",null,law); el("summary",l.edition,ed); editions.set(l.edition,ed);
    }
    const article=t("第","Article ") + l.article + (l.suffix ? "-" + l.suffix : "") + t("条","");
    button(article,editions.get(l.edition),()=>{select.value=String(i);render();}).dataset.index=String(i);
  }
  select.addEventListener("change", render);
  const first = data.groups.findIndex(g => g.readings.some(r => r.anchors.length));
  if (first >= 0) {
    select.value=String(first);
    const button=$("question-list").querySelector('[data-index="'+first+'"]');
    if (button) button.parentElement.open=true;
  }
  render();
})();
