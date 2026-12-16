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
    out.href = path.startsWith("https://") ? path :
      blob + data.sourceRef + "/" + path.split("/").map(encodeURIComponent).join("/");
    return out;
  };
  const models = $("model"), statute = $("statute"), select = $("provision");
  let objectView = "semantics", syntaxVisible=true, disputedOnly=false;
  const syntaxObservers = [];
  let selectedReview = null;
  const headerReview = $("cr-open-editor");
  const setReviewTarget = open => {
    selectedReview = open;
    if (headerReview) headerReview.setAttribute("aria-disabled", String(!open));
  };
  if (headerReview) {
    headerReview.querySelector("span").textContent = t("我的复核", "My review");
    headerReview.onclick = () => selectedReview?.();
    $("cr-editor").setAttribute("aria-label", t("我的复核", "My review"));
  }
  function fields(parent) {
    const list = el("dl", null, parent);
    list.className = "cr-model-fields";
    return list;
  }
  function aiMark(parent, provenance = null) {
    const badge=el(provenance ? "a" : "span","AI",parent);
    badge.className="fr-ai-mark";
    badge.title=provenance
      ? t("此表达式由 AI 形式化，查看来源提交","This expression was formalized by AI; view the source commit")
      : t("Semantics 的 AI 形式化说明，不是法条原文","AI formalization commentary from Semantics, not statutory text");
    badge.setAttribute("aria-label",badge.title);
    if (provenance) badge.href="https://github.com/lean-cn-law/lean-cn-law/commit/"+provenance.commit;
  }
  function pair(parent, key, val = null, interpretation = false) {
    if (val === "") return;
    const row = el("div", null, parent);
    const label=el("dt", key, row);
    if (interpretation) aiMark(label);
    return el("dd", val, row);
  }
  function codeBlock(parent, text) {
    const pre=el("pre",null,parent);
    pre.className="fr-lean-code";
    el("code",text,pre);
  }
  const displayUnknown=t("未登记","Not recorded");
  const fmtDay = day => day ? String(day).replace(/^(\d{4})(\d{2})(\d{2})$/, "$1-$2-$3") : displayUnknown;
  function validityStatus(row, retained) {
    const now=Number(new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Shanghai",year:"numeric",month:"2-digit",day:"2-digit"})
      .formatToParts(new Date()).filter(p=>p.type!=="literal").sort((a,b)=>
        ["year","month","day"].indexOf(a.type)-["year","month","day"].indexOf(b.type)).map(p=>p.value).join(""));
    const reasons={superseded:t("已被替代","Superseded"),repealed:t("已废止","Repealed"),expired:t("已到期","Expired")};
    const windows=retained ? retained.windows : (row ? [row] : []);
    const active=windows.filter(w=>w.scope!=="commencement" && w.firstDay<=now && (!w.endDay || now<w.endDay))
      .sort((a,b)=>b.firstDay-a.firstDay)[0];
    const last=retained ? windows.find(w=>w.edition===retained.editions.at(-1)) : row;
    const ending=last?.endReason==="repealed" || last?.endReason==="expired" ||
      (last?.scope==="provision" && last.endReason==="superseded") ? last : null;
    const earliest=retained?.firstDay || (row?.scope==="provision" ? row.firstDay : null);
    const notBefore=retained?.firstDay || (!retained ? row?.firstDay : null);
    const status=active ? t("有效","In force") :
      ending?.endDay && now>=ending.endDay ? reasons[ending.endReason] :
      notBefore && now<notBefore ? t("尚未生效","Not yet in force") :
      t("当前效力未核实","Current validity unverified");
    return {status, earliest, ending:ending?.endDay, source:(active || ending ||
      (retained ? windows.at(-1) : row))?.source, asOf:fmtDay(now)};
  }
  function compactValidity(parent, row, {edition,retained,provision=false,path}={}) {
    const line=el("div",null,parent);
    line.className="fr-inline-validity";
    line.tabIndex=0;
    const add=(label,value,key) => {
      const field=el("span",null,line);
      field.dataset.field=key;
      el("span",label+t("：",": "),field);
      el("strong",value,field);
    };
    const outcome=validityStatus(row,retained);
    if (edition && !provision) add(t("版别","Edition"),edition,"edition");
    if (path) add(t("条文位置","Provision path"),path,"path");
    add(provision ? t("条文状态","Provision status") : t("效力","Validity"),outcome.status,"status");
    line.querySelector('[data-field="status"]').title=t("截至 ","As of ")+outcome.asOf+t("（中国时间）"," (China time)");
    if (provision) {
      const versionDate = typeof edition === "string" && /^\d{4}-\d{2}-\d{2}$/.test(edition) ? edition : displayUnknown;
      add(t("版本日期","Version date"),versionDate,"version-date");
    } else {
      add(t("生效日期","Effective date"),fmtDay(outcome.earliest),"effective");
    }
    if (retained) add(t("最早保留版","Earliest retained edition"),retained.edition,"retained-edition");
    add(t("终止","Ends"),fmtDay(outcome.ending),"ending");
    if (outcome.source) link(t("效力依据","Validity source"),outcome.source,line);
    return line;
  }
  function renderLeanProjection(parent, projection) {
    if (!projection) return;
    if (projection.kind === "structure") {
      const fields = el("ul",null,parent);
      fields.className = "fr-lean-projection";
      for (const field of projection.fields) {
        const row = el("li",null,fields);
        codeBlock(row, `${field.name} : ${field.type}\n${field.value}`);
        if (field.projection) {
          const details = el("details",null,row);
          el("summary",t("展开字段","Expand field"),details);
          renderLeanProjection(details,field.projection);
        }
      }
    } else if (projection.kind === "function" || projection.kind === "proposition") {
      const proposition = projection.kind === "proposition";
      const signature = el("ul",null,parent);
      signature.className = "fr-lean-projection";
      for (const binder of projection.binders) {
        const row = el("li",null,signature);
        el("span",binder.premise ? t("前提","Premise") : t("参数","Parameter"),row);
        codeBlock(row,binder.premise ? binder.type : `${binder.name} : ${binder.type}`);
      }
      const result = el("li",null,signature);
      el("span",proposition ? t("结论","Conclusion") : t("返回类型","Return type"),result);
      codeBlock(result,projection.result);
    }
  }
  function leanField(dl, reading) {
    const component = reading.component;
    const explicit = component?.reviewType;
    const type = explicit?.type || (reading.candidateContextType ? reading.type :
      component?.valueType || reading.type);
    const value = explicit ? explicit.value : reading.expectedExpression;
    const inputs = explicit?.parameters || [];
    const missing = t("未导出","Not exported");
    const typeField = pair(dl,t("Lean 类型","Lean type"));
    codeBlock(typeField,type || missing);
    const projection = explicit ? explicit.projection :
      (!component || reading.candidateContextType ? reading.reviewProjection : null);
    renderLeanProjection(typeField,projection);
    codeBlock(pair(dl,t("Lean 值","Lean value")),
      value ? (inputs.length ? inputs.join("\n")+"\n\n"+value : value) : missing);
  }
  const sourceCategoryLabels = {
    action:t("动作","Action"), collective:t("人的集合","Collection of persons"),
    coordination:t("并列关系","Coordination"), degreeAdverb:t("程度副词","Degree adverb"),
    ideology:t("主义","Ideology"), modality:t("规范模态","Modality"),
    modification:t("修饰关系","Modification"), organization:t("组织","Organization"),
    organizationType:t("组织类别","Organization category"), punctuation:t("标点","Punctuation"), property:t("属性","Property"),
    qualifier:t("限定词","Qualifier"), quantifier:t("量词","Quantifier"),
    referent:t("所指","Referent"), relation:t("关系","Relation"),
    setCriterion:t("集合判据","Set criterion"), subject:t("主体","Subject"),
    system:t("制度","System"), systemAttribute:t("制度属性","System attribute")
  };
  function compiledTokenRoles(group, reading) {
    if (!reading.component) return [];
    const hits=[];
    for (const anchor of reading.anchors || []) for (const row of group.syntaxRows || []) {
      if (row.source.paragraph !== anchor.paragraph || row.source.quotation !== reading.source?.quotation ||
          row.syntaxChoices?.length) continue;
      const start=row.paragraphSpan[0];
      for (const token of row.tokens || []) if (anchor.start===start+token.span[0] &&
          anchor.end===start+token.span[1]) hits.push(token.roles);
    }
    return hits.length===1 ? hits[0] : [];
  }
  function readingCard(r, parent, spans, editionValidity, group) {
    if (r.norm) {
      const n=r.norm, f=n.fields;
      el("h3",t("Norm 抽取记录","Stored Norm record"),parent);
      compactValidity(parent,editionValidity,{edition:n.edition});
      const dl=fields(parent);
      pair(dl,t("抽取位置","Extraction location"),n.law+" · "+n.location.article+" · "+n.location.paragraph);
      pair(dl,t("读取状态","Read status"),n.read?t("已读","Read"):t("未读：不能当成已核实","Unread: not verified"));
      for(const [key,label] of Object.entries({kind:t("模态","Modality"),who:t("主体","Actor"),
        what:t("规范内容","Rule text"),cond:t("前提","Conditions"),exc:t("例外","Exceptions"),
        when:t("时间","Time"),amt:t("数量","Quantity"),scope:t("范围","Scope"),quote:t("抽取时保存的引句","Stored quotation")})){
        const v=f[key];
        if (Array.isArray(v) && v.length) {
          const list=el("ul",null,pair(dl,label));
          for (const item of v) el("li",item,list);
        } else if (v) pair(dl,label,v);
      }
      pair(dl,t("引用","References"),f.refs.map(x=>[x.law,x.article,x.paragraph].join(" / ")).join("；"));
      const lean=pair(dl,"Lean");
      link(t("Norm 源码","Norm source"),r.module.replaceAll(".","/")+".lean",lean);
      return;
    }
    compactValidity(parent,editionValidity,{edition:r.source?.edition,retained:r.retainedStart});
    const dl = fields(parent);
    const sourceCategory = r.component?.category;
    const domain=r.component?.reviewType?.domain;
    if (domain?.zh && domain?.en) {
      pair(dl,t("对象类别","Object category"),t(domain.zh,domain.en));
      if(domain.form?.zh && domain.form?.en)
        pair(dl,t("模型形式","Model form"),t(domain.form.zh,domain.form.en));
    } else if (sourceCategory) {
      pair(dl,t("类别","Category"),sourceCategoryLabels[sourceCategory] || sourceCategory);
    }
    const syntaxRoles=compiledTokenRoles(group,r);
    if(syntaxRoles.length>1) pair(dl,t("句法位置","Syntactic position"),
      syntaxRoles.slice(1).map(role=>t(role.zh,role.en)).join(" / "));
    const authored = (field, row=r) => Array.isArray(row.aiFields) && row.aiFields.includes(field);
    // These prose fields are the comments emitted from Semantics, not cited law,
    // computed Lean fields, Norm records, or a user's review.
    const sourceComment = field => !r.norm && !!r.source && [
      "conclusion", "roleText", "scopeNote", "scopeFacets", "assumptions", "externalFacts"
    ].includes(field);
    const roleText = r.component?.roleText;
    if (r.conclusion && r.conclusion !== roleText) {
      pair(dl,t("所指与含义","Referent and meaning"),r.conclusion,authored("conclusion") || sourceComment("conclusion"));
    }
    if (roleText) pair(dl,t("句中作用","Role in the sentence"),roleText,authored("roleText") || sourceComment("roleText") || (!!r.component && !r.interpretationLabel &&
      (authored("explanation") || authored("conclusion"))));
    if (r.scopeNote || r.scopeFacets?.length) {
      const scopeAuthored = (!!r.scopeNote && (authored("scopeNote") || sourceComment("scopeNote"))) ||
        (!!r.scopeFacets?.length && (authored("scopeFacets") || sourceComment("scopeFacets")));
      const scope = pair(dl,t("适用范围","Scope"),r.scopeNote || null,scopeAuthored);
      if (r.scopeFacets?.length) {
        const list = el("ul",null,scope);
        for (const {label,description} of r.scopeFacets) {
          const item = el("li",null,list);
          el("strong",label,item);
          item.append(document.createTextNode(`：${description}`));
        }
      }
    }
    const source = r.source;
    if (r.modelReview?.category==="unverified-quotation") {
      el("blockquote",source?.quotation,pair(dl,t("模型自带引文（未核独立原文）","Compiled quotation (not independently checked)")));
    }
    const methods={literal:t("文义","Textual"),systematic:t("体系","Systematic"),
      purposive:t("目的","Purposive"),historical:t("历史","Historical"),constitutional:t("宪法","Constitutional")};
    const scopeEffects = {
      restricted:t("限缩","Restricted"), expanded:t("扩张","Expanded"), unchanged:t("不变","Unchanged")
    };
    const candidateStatuses = {
      activeAuthoritative:t("有权规范已确认","Confirmed by an authoritative source"),
      admissibleOpen:t("仍属可接受的候选","Open admissible interpretation"),
      unverified:t("待复核","Pending review"),
      supersededByAuthority:t("已被有权规范取代","Superseded by an authoritative source"),
      counterfactual:t("反事实或修法方案","Counterfactual or draft amendment")
    };
    const scopeEffect = scopeEffects[r.scopeEffect];
    const candidateStatus = candidateStatuses[r.candidateStatus];
    const roles={relatedProvision:t("关联条文","Related provision"),companionNorm:t("配套规范","Companion norm"),
      authoritativeInterpretation:t("有权解释","Authoritative interpretation"),historicalText:t("历史文本","Historical text")};
    if (r.methods?.length || r.assumptions?.length || r.externalFacts?.length || r.supportingDetails?.length) {
      pair(dl,t("解释方法","Methods"),(r.methods||[]).map(x=>methods[x]||x).join(" · "),authored("methods"));
    }
    if (scopeEffect) pair(dl,t("范围效果","Effect on scope"),scopeEffect,authored("scopeEffect"));
    if (candidateStatus) pair(dl,t("采纳状态","Acceptance status"),candidateStatus);
    if (r.assumptions?.length || r.externalFacts?.length || r.supportingDetails?.length) {
      for (const [name,list,field] of [[t("建模假设","Model assumptions"),r.assumptions,"assumptions"],
          [t("须另认定的事实","Facts requiring separate determination"),r.externalFacts,"externalFacts"]]) {
        if (!list?.length) continue;
        const ul=el("ul",null,pair(dl,name,null,authored(field) || sourceComment(field)));
        for (const fact of list) el("li",fact,ul);
      }
      for (const basis of r.supportingDetails||[]) {
        const b=basis.source;
        const dd=pair(dl,roles[basis.role]||t("补充法源","Supporting source"));
        el("p",[b.law,b.edition,b.article,b.paragraph].filter(Boolean).join(" · "),dd);
        if (basis.scopeNote) {
          const note=el("p",null,dd);
          const label=el("strong",t("依据说明","Source note"),note);
          if (authored("scopeNote", basis) || sourceComment("scopeNote")) aiMark(label);
          note.append(document.createTextNode(t("：",": ")+basis.scopeNote));
        }
        if (b.quotation) el("blockquote",b.quotation,dd);
      }
    }
    const examples = r.component?.reviewType?.examples;
    if (examples?.length) {
      const section = pair(dl,t("条件示例","Conditional examples"));
      for (const example of examples) {
        const details = el("details",null,section);
        const summary=el("summary",null,details);
        const label=el("strong",t("示例说明","Example note"),summary);
        if (!r.norm) aiMark(label);
        summary.append(document.createTextNode(t("：",": ")+example.summary));
        codeBlock(details,example.statement);
      }
    }
    leanField(dl,r);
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
  const syntaxIssueTypes=[
    {kind:"syntax.segmentation",layer:"syntax"},
    {kind:"syntax.grouping",layer:"syntax"},
    {kind:"syntax.attachment",layer:"syntax"},
    {kind:"syntax.coordination-scope",layer:"syntax"},
    {kind:"syntax.edition",layer:"syntax"}
  ];
  const modelIssueTypes=[
    {kind:"semantics.scope",layer:"semantics"},
    {kind:"semantics.relation-or-value",layer:"semantics"},
    {kind:"semantics.interpretation",layer:"semantics"},
    {kind:"semantics.edition",layer:"semantics"}
  ];
  function issuesFor(reading){
    const registered=data.reviewIssueTypes||[];
    if (reading?.norm) return registered.filter(issue=>issue.layer==="norm-review");
    if (reading?.syntaxNode && !reading.syntaxModel) return syntaxIssueTypes;
    const model=[...registered.filter(issue=>issue.kind==="semantics.definite-omission" ||
      issue.kind==="alignment.ambiguous-source" || issue.kind==="alignment.unresolved-mapping"),...modelIssueTypes];
    return reading?.syntaxNode ? [...syntaxIssueTypes,...model] : model;
  }
  const issueLabels={
    "syntax.segmentation":t("分词或分句边界不对","Incorrect token or clause boundary"),
    "syntax.grouping":t("句法分层不对","Incorrect phrase grouping"),
    "syntax.attachment":t("修饰或归属对象不对","Incorrect attachment"),
    "syntax.coordination-scope":t("并列项或并列范围不对","Incorrect coordination members or scope"),
    "syntax.edition":t("句法分析用错版本","Syntax analysis from the wrong edition"),
    "semantics.scope":t("法律模型范围过宽或过窄","Legal model scope too broad or too narrow"),
    "semantics.relation-or-value":t("法律关系或模型值不对","Incorrect legal relation or model value"),
    "semantics.interpretation":t("解释或解释依据不对","Incorrect reading or grounds for the reading"),
    "semantics.edition":t("法律模型用错版本","Legal model from the wrong edition"),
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
    const questions = [...(group.reviewQuestions || []),...(group.syntaxReviewQuestions || [])]
      .filter(q => !only || q.manifest.id === only.q);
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
      formalizations:only ? group.readings.flatMap(r=>[r,...(r.alternatives||[])]).filter(r=>
        r.modelReview?.pointId===only.point || r.anchors.some(a=>a.pointId===only.point)) : group.readings,
      normObjects:(group.norms||[]).filter(r=>!only || r.modelReview?.pointId===only.point).map(r=>r.norm),
      readingsWithoutQuestion:group.readings.filter(r=>!r.modelReview && !r.anchors.length)
        .map(r=>({declaration:r.declaration,source:r.source,conclusion:r.conclusion})),
      packets},null,2),"application/json");
  }
  function reviewPoint(group, span, reading) {
    const target=reading?.component ? span : reading?.modelReview || span;
    if (!target) return null;
    const questions=reading?.syntaxNode ? group.syntaxReviewQuestions : group.reviewQuestions;
    const q = (questions || []).find(x => x.paragraph === target.paragraph);
    const point = q?.manifest.points.find(p => p.id === target.pointId);
    return point ? {q, target, point} : null;
  }
  function reviewEditor(group, span, card, reading, onSelect) {
    const match = reviewPoint(group, span, reading);
    if (!match) return;
    const {q, target, point} = match;
    const right=$("formalization-editor");
    const buildReview = () => {
      // Reuse the pinned Zhang form's DOM, including its controls and native CSS.
      const pane=$("comments");
      const panel=el("section",null);
      if (pane?.querySelector(".review-comment-form")) panel.append(...Array.from(pane.children,n=>n.cloneNode(true)));
      else panel.innerHTML='<h2 class="review-comment-header">'+t("我的复核","My review")+'</h2>'+
        '<form class="review-comment-form" id="review-comment-form">'+
        '<div id="review-comment-scope"><div id="review-comment-context"><strong id="review-comment-heading"></strong>'+
        '<span id="review-comment-model"></span></div></div>'+
        '<fieldset class="review-comment-field" id="review-comment-verdict"><legend></legend><div class="review-choices"></div></fieldset>'+
        '<label class="review-comment-field"><textarea id="review-comment-reason" required></textarea></label>'+
        '<fieldset class="review-comment-field"><legend></legend><div class="review-comment-tags"></div></fieldset>'+
        '<label class="review-comment-field"><textarea id="review-comment-evidence"></textarea></label>'+
        '<div class="review-comment-actions"><button id="review-comment-save" type="submit"></button></div>'+
        '<p id="review-comment-status" class="review-comment-status" role="status"></p></form>';
      const byOriginalId=name=>panel.querySelector("#review-comment-"+name);
      const controls=byOriginalId("form");
      const scope=byOriginalId("scope");
      scope.hidden=false;
      byOriginalId("heading").textContent=reading?.syntaxNode ?
        (reading.syntaxModel ? t("短语模型","Phrase model") : t("句法节点","Syntax node")) :
        reading?.norm?t("Norm 记录","Norm record"):t("解释","Interpretation");
      byOriginalId("model").textContent=reading?.interpretationLabel || reading?.declaration || "";
      for (const name of ["return","copy","source","copy-fallback"]) byOriginalId(name)?.remove();
      const description=panel.querySelector(".review-comment-intro") || el("p",null);
      description.className="review-comment-intro";
      description.textContent=t("意见仅保存在本页，可导出。","Assessments stay in this page and can be exported.");
      if (q.sourceKind==="compiled-quotation") description.textContent+=" "+t(
        "仅有库内编译引文，请另核独立原文。","Only the compiled quotation is available; check an independent source.");
      if (q.sourceKind==="independently-reconstructed") description.textContent+=" "+t(
        "该版正文由固定原文与修正案逐次重建，不是独立发布的整合文本。",
        "This edition is reconstructed from pinned base text and amendments, not a separately published consolidation.");
      controls.before(description);
      const prompt=el("p",point.prompt);
      prompt.className="review-comment-intro";
      scope.after(prompt);
      if (target !== span) el("p",t("选区：","Selected text: ")+span.term,scope);
      const verdict=byOriginalId("verdict");
      verdict.querySelector("legend").textContent=reading?.syntaxNode && !reading.syntaxModel ?
        t("句法核对","Syntax assessment") : t("对照判断","Formalization assessment");
      const choices=verdict.querySelector(".review-choices");
      choices.replaceChildren();
      for (const [key,[label]] of Object.entries(decisions)) {
        const option=el("label",null,choices);
        const input=el("input",null,option);
        input.type="radio"; input.name="decision"; input.value=key; input.required=true;
        option.append(document.createTextNode(label));
      }
      const tags=controls.querySelector(".review-comment-tags");
      tags.previousElementSibling.textContent=t("问题类型（可不选）","Issue type (optional)");
      tags.replaceChildren();
      const availableIssues=issuesFor(reading);
      for (const [key,label] of [["",t("不指定","Unspecified")],...availableIssues.map(x=>[x.kind,issueLabels[x.kind]||x.kind])]) {
        const tag=el("label",null,tags); tag.className="review-comment-tag";
        const input=el("input",null,tag);
        input.type="radio"; input.name="issueType"; input.value=key; input.checked=key==="";
        el("span",label,tag);
      }
      const reason=byOriginalId("reason"), sources=byOriginalId("evidence");
      function relabel(input,label,placeholder) {
        input.parentElement.replaceChildren(document.createTextNode(label),input);
        input.placeholder=placeholder;
        input.value="";
      }
      relabel(reason,t("复核理由","Reasoning"),t("哪段原文或哪个模型字段支持你的判断？","Which passage or model field supports your assessment?"));
      relabel(sources,t("依据（每行一项）","Sources (one per line)"),t("可填写法源、条文或链接。","Add sources, provisions or links."));
      const actions=controls.querySelector(".review-comment-actions");
      const actor=el("label",t("复核人标识","Reviewer ID"),null);
      actor.className="review-comment-field";
      const user=el("input",null,actor);
      user.required=true; user.pattern="[A-Za-z0-9][A-Za-z0-9._\\-]{0,63}"; user.maxLength=64;
      actions.before(actor);
      byOriginalId("save").textContent=t("保存本轮意见","Save assessment");
      const note=byOriginalId("status");
      note.textContent="";
      for (const node of panel.querySelectorAll("[id]")) node.id="fr-"+node.id;
      for (const node of panel.querySelectorAll("[for]")) node.htmlFor="fr-"+node.htmlFor;
      const history=el("details",null,panel);
      history.className="cr-model";
      el("summary",t("本对象的复核记录","Review history for this object"),history);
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
      controls.addEventListener("submit", e => {
        e.preventDefault();
        const choice=choices.querySelector("input:checked")?.value;
        const issue=tags.querySelector("input:checked")?.value;
        const refs=sources.value.split(/\n/).map(x=>x.trim()).filter(Boolean);
        if (!choice || !reason.value.trim() || (!refs.length && choice!=="evidenceInsufficient")) {
          note.textContent=t("请填写理由；不是「材料不足」时还须填写依据。","Enter a reason; assessments other than insufficient evidence also need sources."); return;
        }
        const m=q.manifest, rows=localRecords.get(m.id)||[];
        const pkey=q.pointKeys[point.id];
        const revision=1+rows.filter(r=>r.actor===user.value && r.point_key===pkey).length;
        const problem=availableIssues.find(x=>x.kind===issue);
        rows.push({schema:"review-point-record/1",demo:true,id:m.id,key:m.key,edition:m.edition,
          point_id:point.id,point_key:pkey,actor:user.value,kind:"human",round:1,revision,
          decision:choice,assessment:decisions[choice][1],issueType:problem?.kind||null,
          layer:problem?.layer||null,reportField:problem?.reportField||null,
          modelDeclaration:reading?.declaration||span.mapping,objectKind:reading?.syntaxNode ? (reading.syntaxModel && problem?.layer!=="syntax"?"phrase-model":"syntax") : reading?.norm?"norm":"semantics",selectedPointId:span.pointId,
          selectedAnchor:{field:"quote",start:span.start,quote:span.term},
          reason:reason.value.trim(),sources:refs});
        localRecords.set(m.id, rows);
        markLocalDisagreements(group);
        renderHistory();
        onSelect();
        note.textContent=t("已暂存在本页，可导出；没有发送。","Saved in this page. You can export it; nothing was sent.");
      });
      button(t("导出这一争点","Export this point"),actions,()=>exportPacket(group,{q:q.manifest.id,point:point.id}));
      const downloads=el("details",null,panel);
      downloads.className="cr-model-meta";
      el("summary",t("题包与校验材料","Question and validation files"),downloads);
      button(t("下载争点清单","Download points"),downloads,()=>download("points.json",JSON.stringify(q.manifest,null,2),"application/json"));
      button(t("下载题目","Download question"),downloads,()=>
        download("questions.jsonl",JSON.stringify({ ...q.question, group:"premises", choices:labels })+"\n","application/x-ndjson"));
      button(t("下载校验材料","Download validation data"),downloads,()=>
        download("review-data.json",JSON.stringify({edition:q.manifest.edition, groups:[[q.question],[],[],[]]},null,2),"application/json"));
      button(t("导出本题意见","Export assessment"),downloads,()=>{
        const rows=localRecords.get(q.manifest.id)||[];
        download("records.jsonl",rows.map(r=>JSON.stringify(toT01(r))).join("\n")+"\n","application/x-ndjson");
      });
      return panel;
    };
    const label=reading?.syntaxNode ? t("复核此层","Review this level") :
      reading?.norm?t("复核此 Norm","Review this Norm"):t("复核此模型","Review this model");
    let panel = null;
    const showPanel = (focus) => {
      if (!panel || (!right && !panel.isConnected)) panel=buildReview();
      if (!right) { panel.classList.add("fr-inline-review"); card.append(panel); return; }
      if (!panel.isConnected) right.replaceChildren(panel);
      const dialog=$("cr-editor");
      if (!dialog.open) {
        if (matchMedia("(min-width: 1200px)").matches) dialog.open=true;
        else dialog.showModal();
      }
      if (focus) (right.querySelector(".review-choices input:checked") || right.querySelector(".review-choices input"))?.focus();
    };
    const open = () => {
      setReviewTarget(open);
      onSelect();
      showPanel(true);
    };
    const selectCard = () => {
      setReviewTarget(open);
      onSelect();
      if (right && matchMedia("(min-width: 1200px)").matches && $("cr-editor").open) showPanel(false);
    };
    const actions=el("div",null,card);
    actions.className="cr-model-actions";
    button(label,actions,open).className="cr-comment-opinion";
    return selectCard;
  }
  function markLocalDisagreements(group) {
    const disputed = new Set();
    for (const q of [...(group.reviewQuestions || []),...(group.syntaxReviewQuestions || [])]) {
      const latest = new Map();
      for (const row of localRecords.get(q.manifest.id) || [])
        latest.set(row.actor + ":" + row.point_id, row);
      for (const row of latest.values()) if (row.decision==="mismatch") disputed.add(row.selectedPointId || row.point_id);
    }
    for (const node of statute.querySelectorAll("[data-points]")) {
      const flag=(node.dataset.points||"").split(" ").some(p=>disputed.has(p));
      node.classList.toggle("fr-disputed",flag);
      const message=t("本页有异议，未提交","Unsubmitted objection in this page");
      const label=node.dataset.baseLabel;
      if (flag || label) {
        node.title=[label,flag?message:null].filter(Boolean).join(" · ");
        node.setAttribute("aria-label",flag && !label ? node.textContent+" · "+message : node.title);
      } else {node.removeAttribute("title"); node.removeAttribute("aria-label");}
    }
  }
  function resetReview() {
    setReviewTarget(null);
    const editor = $("formalization-editor");
    if (editor) editor.textContent = t("请选择一个对象进行复核。", "Select an object to review.");
  }
  function distribution(root, group, entries) {
    root.replaceChildren();
    const unique = new Map();
    for (const [reading, spans] of entries) {
      const found = reviewPoint(group, spans[0] || reading.anchors[0], reading);
      if (found) unique.set(found.q.manifest.id + ":" + found.point.id, found);
    }
    const head=el("div",null,root);
    head.className="cr-stats-head";
    el("h3",t("判断分布","Assessment breakdown"),head).id="fr-stats-title";
    const sample=[];
    for (const {q,point} of unique.values()) {
      const latest = new Map();
      for (const r of localRecords.get(q.manifest.id) || []) if (r.point_id===point.id) latest.set(r.actor,r);
      sample.push(...latest.values());
    }
    el("span",t("人工复核 ","Human reviews ")+sample.length,head).className="cr-summary";
    const chart=el("div",null,root);
    chart.id="fr-stats-chart";
    const groups=el("div",null,chart);
    groups.id="fr-stats-groups";
    const reasons=el("div",null,root);
    reasons.id="fr-stats-reasons";
    reasons.hidden=true;
    const counts=new Map();
    for (const row of sample) counts.set(row.decision,(counts.get(row.decision)||0)+1);
    if (!counts.size) groups.textContent=t("本页尚无已保存的复核判断。","No saved assessments in this page.");
    for (const [key,count] of counts) {
      const control=button("",groups,()=>{
        const expand=control.getAttribute("aria-expanded")!=="true";
        for (const item of groups.querySelectorAll("button")) item.setAttribute("aria-expanded",String(expand && item===control));
        reasons.hidden=!expand;
        reasons.replaceChildren();
        if (expand) for (const row of sample.filter(r=>r.decision===key)) {
          const article=el("article",null,reasons);
          el("strong",t("本页已保存","Saved here"),article);
          el("p",row.reason,article);
          if (row.sources?.length) el("p",row.sources.join("\n"),article);
        }
      });
      control.className="cr-distribution-row";
      control.setAttribute("aria-controls","fr-stats-reasons");
      control.setAttribute("aria-expanded","false");
      el("span",decisions[key][0],control);
      const bar=el("span",null,control);
      bar.className="cr-bar";
      bar.setAttribute("aria-hidden","true");
      const ratio=100*count/sample.length;
      el("i",null,bar).style.width=ratio+"%";
      el("span",count+t(" 份"," / "+sample.length),control).className="cr-stats-count";
      el("strong",Number(ratio.toFixed(1))+"%",control);
      control.insertAdjacentHTML("beforeend",chevronSvg);
    }
    root.hidden=false;
  }
  const chevronSvg='<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 9 7 7 7-7"/></svg>';
  function showReadingReferences(readingId=null) {
    const changed=new Set();
    for(const marker of statute.querySelectorAll(".fr-syntax-ref")){
      const hidden=typeof readingId!=="string" || marker.dataset.readingId!==readingId;
      if(marker.hidden!==hidden) changed.add(marker.closest(".fr-paragraph"));
      marker.hidden=hidden;
    }
    for(const line of changed) if(line)
      requestAnimationFrame(()=>line.dispatchEvent(new Event("syntax-layout")));
  }
  function show(group, entries, pressed, selection=null) {
    showReadingReferences();
    const oldScroll = pressed ? [window.scrollX, window.scrollY] : null;
    document.documentElement.style.removeProperty("--fr-retained-page-height");
    const selectedLine=pressed?.closest?.(".fr-paragraph");
    for (const line of statute.querySelectorAll(".fr-syntax-on"))
      if (!selection || line!==selectedLine) line.dispatchEvent(new Event("syntax-clear"));
    for (const node of statute.querySelectorAll(".fr-term")) node.setAttribute("aria-pressed", String(node === pressed));
    models.replaceChildren();
    resetReview();
    const isNorm = objectView === "norm";
    const grouped = new Map();
    const competingReadings = new Set();
    if (pressed) {
      for (const {span,reading} of entries) {
        if (!isNorm && reading.alternatives?.length) {
          for (const option of reading.alternatives) {
            grouped.set(option, option.anchors || []);
            competingReadings.add(option);
          }
        } else {
          if (!grouped.has(reading)) grouped.set(reading,[]);
          grouped.get(reading).push(span);
        }
      }
    }
    if (!pressed) return;
    if (selection) {
      const details=fields(models);
      pair(details,t("句法层级","Syntactic level"),selection.label);
      pair(details,t("原文","Source text"),selection.text);
      if (selection.description)
        pair(details,t("本层描述","Description of this level"),selection.description,true);
      const candidate=group.syntaxNodeReadings?.find(row=>row.declaration===selection.reviewKey);
      const model=candidate?.syntaxModel;
      if (candidate?.scopeFacets?.length) {
        const list=el("ul",null,pair(details,t("适用范围","Scope"),null,true));
        for(const facet of candidate.scopeFacets){
          const row=el("li",null,list);
          el("strong",facet.label,row);
          row.append(document.createTextNode("："+facet.description));
        }
      }
      if (model) {
        const typeField=pair(details,t("Lean 类型","Lean type"));
        codeBlock(typeField,model.type);
        codeBlock(pair(details,t("Lean 值","Lean value")),
          [...(model.parameters||[]),model.value].join("\n"));
        if (model.examples?.length) {
          const list=el("ol",null,pair(details,t("模型示例","Model examples")));
          for (const example of model.examples) {
            const row=el("li",example.summary,list);
            codeBlock(row,example.statement);
          }
        }
      } else {
        codeBlock(pair(details,t("Lean 类型","Lean type")),candidate?.type || "CnLaw.Syntax.Tree");
      }
      if (candidate?.anchors[0]) {
        const activate=reviewEditor(group,candidate.anchors[0],models,candidate,()=>{});
        if (activate) activate();
      }
    } else if (!grouped.size) {
      el("p",t("所选位置没有已绑定的模型。","No model is bound to this selection."),models);
    }
    if (!grouped.size) return;
    const summary=el("section",null,models);
    summary.className="fr-distribution";
    summary.id="fr-stats";
    summary.hidden=true;
    summary.setAttribute("aria-labelledby","fr-stats-title");
    summary.setAttribute("aria-live","polite");
    if (pressed) distribution(summary,group,grouped);
    for (const [reading, spans] of grouped) {
      // Match the original Zhang modelCard structure; the form uses our own object.
      const card = el("details", null, models);
      card.className="cr-model fr-object-card";
      const competing = competingReadings.has(reading);
      card.open=Boolean(pressed && !competing);
      card.dataset.objectKind=isNorm?"norm":"semantics";
      card.dataset.declaration=reading.declaration;
      const header=el("summary",null,card);
      el("strong",isNorm ? "Norm" : t("解释","Interpretation"),header);
      const title=isNorm ? (reading.norm.fields.quote || reading.source?.quotation || "") :
        (reading.interpretationLabel || spans[0]?.term || reading.component?.term || reading.source?.quotation || "");
      const sourceTitle=el("span",title,header);
      sourceTitle.className="cr-model-role";
      sourceTitle.title=title;
      const chevron=el("span",null,header);
      chevron.className="cr-chevron";
      chevron.setAttribute("aria-hidden","true");
      chevron.innerHTML=chevronSvg;
      const exact=group.provisionValidityDetails?.filter(r=>r.path.join(".")===reading.source?.paragraph);
      readingCard(reading, card, spans, exact?.length===1 ? exact[0] : group.provisionValidity || group.editionValidity, group);
      const selection = spans[0] || reading.modelReview || reading.anchors[0];
      if (selection) {
        const showDistribution=()=>distribution(summary,group,[[reading,spans]]);
        const selectCard = reviewEditor(group, selection, card, reading,showDistribution);
        if (selectCard && pressed && !competing) selectCard();
        if (selectCard && competing) {
          button(t("复核此解释","Review this interpretation"),card,()=>{
            showReadingReferences(reading.readingId);
            selectCard();
          });
        }
        card.addEventListener("toggle", event => {
          if (event.target !== card) return;
          if (!card.open) {
            if (reading.readingId && [...statute.querySelectorAll(".fr-syntax-ref:not([hidden])")]
                .some(marker=>marker.dataset.readingId===reading.readingId)) showReadingReferences();
            return;
          }
          showReadingReferences(reading.readingId);
          if (selectCard) selectCard();
          else if (!competing) {
            resetReview();
            showDistribution();
          }
        });
      }
    }
    if (oldScroll) {
      // Changing the cards must not move the reading position. Only retain extra
      // height when a shorter card list would otherwise clamp the current scroll.
      const targetHeight=oldScroll[1]+window.innerHeight;
      if (document.scrollingElement.scrollHeight<targetHeight) {
        document.documentElement.style.setProperty("--fr-retained-page-height",targetHeight+"px");
      }
      const keepPosition=()=>{
        if (window.scrollX!==oldScroll[0] || window.scrollY!==oldScroll[1]) {
          window.scrollTo({left:oldScroll[0],top:oldScroll[1],behavior:"instant"});
        }
      };
      keepPosition();
      requestAnimationFrame(keepPosition);
    }
  }
  // AI: Brackets follow rendered glyphs; the law and grouping come only from compiled syntax.
  function annotateSyntax(line, chunks, rows, controls, selectSyntax) {
    const groups=[];
    let groupOffset=0, groupIndex=0, selectedGroup=null;
    const scan=(node,start,depth)=>{
      if ("text" in node) return start+[...node.text].length;
      let end=start;
      for(const child of node.children) end=scan(child,end,depth+1);
      if(node.role!=="sentence" && end>start+1)
        groups.push({start,end,depth,role:node.role,description:node.description || null,
          reviewKey:node.reviewKey,id:groupOffset+(++groupIndex)});
      return end;
    };
    let maxDepth=0, nextOffset=0;
    const offsets=new Map();
    for(const row of rows){
      offsets.set(row,nextOffset);
      let mostGroups=0;
      for(const tree of [row.tree,...(controls.get(row)?.alternatives||[]).map(choice=>choice.tree)]){
        groups.length=0;
        groupIndex=0;
        scan(tree,0,0);
        maxDepth=Math.max(maxDepth,...groups.map(group=>group.depth));
        mostGroups=Math.max(mostGroups,groups.length);
      }
      nextOffset+=mostGroups;
    }
    const rebuild=()=>{
      groups.length=0;
      for(const row of rows){
        const control=controls.get(row);
        const tree=control?.alternatives[Number(control.select.value)-1]?.tree||row.tree;
        groupOffset=offsets.get(row);
        groupIndex=0;
        scan(tree,row.paragraphSpan[0],0);
      }
    };
    rebuild();
    if(!groups.length && !controls.size) return;
    line.classList.add("fr-syntax-on");
    const laneStep=11;
    const lineHeight=(38+(maxDepth+1)*laneStep)+"px";
    const svg=document.createElementNS("http://www.w3.org/2000/svg","svg");
    svg.classList.add("fr-syntax-lines");
    svg.setAttribute("aria-label",t("原文句法连线","Syntax marks above the text"));
    line.append(svg);
    const labels=new Map(rows.flatMap(row=>(row.tokens||[]).flatMap(token=>
      token.roles.map(role=>[role.key,t(role.zh,role.en)]))));
    const label = role => labels.get(role)||role;
    const clearSyntax=()=>{
      selectedGroup=null;
      for(const chunk of chunks) chunk.text.parentElement?.classList.remove("fr-syntax-selected");
      for(const path of svg.querySelectorAll("path")) path.classList.remove("fr-syntax-current");
    };
    line.addEventListener("syntax-clear",clearSyntax);
    const rects=(lo,hi)=>chunks.flatMap(({text,start,end})=>{
      const a=Math.max(lo,start), b=Math.min(hi,end);
      if(a>=b) return [];
      const chars=[...text.data], range=document.createRange();
      range.setStart(text,chars.slice(0,a-start).join("").length);
      range.setEnd(text,chars.slice(0,b-start).join("").length);
      return [...range.getClientRects()].filter(r=>r.width>0);
    });
    const draw=()=>{
      if(!line.isConnected) return;
      const inline=[...line.children].filter(node=>node!==svg);
      line.style.removeProperty("height");
      for(const node of inline) node.style.removeProperty("--fr-row-shift");
      if (!syntaxVisible) {
        line.style.removeProperty("line-height");
        svg.replaceChildren();
        return;
      }
      line.style.lineHeight=lineHeight;
      const box=line.getBoundingClientRect(), style=getComputedStyle(line);
      const startEdge=Number.parseFloat(style.paddingLeft)||0;
      const endEdge=box.width-(Number.parseFloat(style.paddingRight)||0);
      svg.replaceChildren();
      const make=(tag,attr)=>{
        const node=document.createElementNS(svg.namespaceURI,tag);
        for(const [key,value] of Object.entries(attr)) node.setAttribute(key,String(value));
        svg.append(node); return node;
      };
      // AI: Use natural browser wraps; compact only unbroken inline boxes.
      // No node is split or re-tokenized, and wide unmarked text keeps its natural wrap.
      const visual=[];
      const rowFor=rect=>{
        let row=visual.find(item=>Math.abs(item.top-rect.top)<6);
        if(!row){row={top:rect.top,bottom:rect.bottom,depths:new Set(),delta:0};visual.push(row);}
        row.bottom=Math.max(row.bottom,rect.bottom);
        return row;
      };
      for(const r of rects(0,Number.MAX_SAFE_INTEGER))rowFor(r);
      const placed=groups.map(group=>{
        const parts=new Map();
        for(const r of rects(group.start,group.end)){
          const row=rowFor(r);
          row.depths.add(group.depth);
          const part=parts.get(row)||{row,left:r.left,right:r.right};
          part.left=Math.min(part.left,r.left); part.right=Math.max(part.right,r.right);
          parts.set(row,part);
        }
        return {group,lines:[...parts.values()].sort((a,b)=>a.row.top-b.row.top)};
      });
      const placements=inline.map(node=>{
        const boxes=[...node.getClientRects()].filter(r=>r.width && r.height);
        const near=boxes[0] && [...visual].sort((a,b)=>Math.abs(a.top-boxes[0].top)-Math.abs(b.top-boxes[0].top))[0];
        return {node,boxes,row:near};
      });
      if(visual.length && placements.every(item=>item.boxes.length<=1)){
        let y=box.top+2;
        for(const row of visual.sort((a,b)=>a.top-b.top)){
          const depth=row.depths.size;
          const desired=y+(depth ? 7+laneStep*(depth-1) : 0);
          row.delta=desired-row.top;
          y=row.bottom+row.delta+9;
        }
        for(const {node,row} of placements)
          if(row && row.delta)node.style.setProperty("--fr-row-shift",row.delta+"px");
        line.style.height=Math.ceil(y-box.top)+"px";
      }
      for(const {group,lines} of placed) for(const [i,part] of lines.entries()){
        const starts=i===0, ends=i===lines.length-1;
        const x=starts ? part.left-box.left+1 : startEdge;
        const z=ends ? part.right-box.left-1 : endEdge;
        if(z<=x) continue;
        const lane=[...part.row.depths].sort((a,b)=>b-a).indexOf(group.depth);
        const y=part.row.top+part.row.delta-box.top-4-lane*laneStep;
        const d=(starts ? `M ${x} ${y+4} V ${y}` : `M ${x} ${y}`) +
          ` H ${z}` + (ends ? ` V ${y+4}` : "");
        const path=make("path",{d,class:`fr-syntax-line fr-syntax-${group.role}`});
        path.dataset.startCap=String(starts);
        path.dataset.endCap=String(ends);
        path.dataset.syntaxGroup=String(group.id);
        if (group.reviewKey) {
          path.dataset.reviewKey=group.reviewKey;
          const g=data.groups[Number(select.value || 0)];
          const rec=g?.syntaxNodeReadings?.find(r=>r.declaration===group.reviewKey);
          if (rec?.anchors?.[0]?.pointId) path.dataset.points=rec.anchors[0].pointId;
        }
        path.dataset.baseLabel=label(group.role);
        const title=document.createElementNS(svg.namespaceURI,"title");
        title.textContent=label(group.role); path.append(title);
        path.setAttribute("role","button");
        path.setAttribute("tabindex",starts?"0":"-1");
        path.setAttribute("aria-label",label(group.role));
        path.classList.toggle("fr-syntax-current",group.id===selectedGroup?.id);
        if (lines.length>1) {
          const number=make("text",{x:x+3,y,class:"fr-syntax-continuation",
            "dominant-baseline":"central","aria-hidden":"true","data-syntax-group":group.id});
          number.textContent=String(group.id);
        }
        const selectGroup=()=>{
          selectedGroup=group;
          for(const chunk of chunks) chunk.text.parentElement?.classList.toggle("fr-syntax-selected",
            chunk.start<group.end && chunk.end>group.start);
          for(const stroke of svg.querySelectorAll("path")) stroke.classList.toggle("fr-syntax-current",
            stroke.dataset.syntaxGroup===String(group.id));
          selectSyntax({...group,label:label(group.role)},path);
        };
        // AI: A 9 px click band in an 11 px lane, without vertical caps.
        // The visible caps can approach other rows, but they never steal a click.
        const hit=make("path",{d:`M ${x} ${y} H ${z}`,class:"fr-syntax-hit","aria-hidden":"true"});
        hit.addEventListener("click",selectGroup);
        path.addEventListener("click",selectGroup);
        path.addEventListener("keydown",event=>{
          if(event.key==="Enter"||event.key===" "){ event.preventDefault(); selectGroup(); }
        });
      }
      const active=data.groups[Number(select.value || 0)];
      if (active) markLocalDisagreements(active);
    };
    for(const [row,{select:picker}] of controls) picker.addEventListener("change",()=>{
      const [start,end]=row.paragraphSpan;
      if(selectedGroup && selectedGroup.start>=start && selectedGroup.end<=end){
        clearSyntax();
        selectSyntax(null,null);
      }
      rebuild();
      draw();
    });
    line.addEventListener("syntax-layout",draw);
    if(window.ResizeObserver){
      let width=-1;
      const observer=new ResizeObserver(([entry])=>{
        // AI: Compacting line height must not itself enqueue another redraw.
        if (Math.abs(entry.contentRect.width-width)<0.5) return;
        width=entry.contentRect.width;
        draw();
      });
      observer.observe(line); syntaxObservers.push(observer);
    }
    document.fonts?.ready.then(draw);
    draw();
    queueMicrotask(draw);
    requestAnimationFrame(draw);
  }
  function render() {
    const g = data.groups[Number(select.value || 0)];
    for(const observer of syntaxObservers.splice(0)) observer.disconnect();
    statute.replaceChildren();
    const articleHeading=$("article-heading"), articleStatus=$("article-status");
    articleHeading.replaceChildren();
    articleStatus.replaceChildren();
    for (const b of $("question-list").querySelectorAll("button")) b.setAttribute("aria-current",String(b.dataset.index===select.value));
    if (!g) { models.replaceChildren(); return; }
    const l = g.location;
    const heading = el("div",null,articleHeading);
    heading.className="fr-section-head";
    el("h2", t("第", "Article ") + l.article + t("条", ""), heading);
    const actions = el("div", null, heading);
    actions.className = "fr-article-actions";
    const choices = el("div", null, actions);
    choices.className = "fr-object-views";
    choices.setAttribute("role", "group");
    choices.setAttribute("aria-label", t("条文视图", "Article view"));
    for (const [view, label] of [["semantics", t("解释", "Interpretations")], ["norm", t("Norm 形式", "Norm")]]) {
      const toggle = button(label, choices, () => {
        if (objectView === view) return;
        objectView = view;
        render();
        statute.querySelector('[data-object-view="' + view + '"]')?.focus({preventScroll:true});
      });
      toggle.dataset.objectView = view;
      toggle.setAttribute("aria-pressed", String(objectView === view));
    }
    if (objectView!=="norm") {
      const toggleSyntax=button(t("句法","Syntax"),actions,()=>{
        syntaxVisible=!syntaxVisible;
        toggleSyntax.setAttribute("aria-pressed",String(syntaxVisible));
        statute.classList.toggle("fr-syntax-hidden",!syntaxVisible);
        for (const line of statute.querySelectorAll(".fr-syntax-on"))line.dispatchEvent(new Event("syntax-layout"));
      });
      toggleSyntax.setAttribute("aria-pressed",String(syntaxVisible));
    }
    const disputes=button(t("争议项","Disputed"),actions,()=>{
      disputedOnly=!disputedOnly;
      disputes.setAttribute("aria-pressed",String(disputedOnly));
      statute.classList.toggle("fr-disputes-only",disputedOnly);
    });
    disputes.setAttribute("aria-pressed",String(disputedOnly));
    statute.classList.toggle("fr-disputes-only",disputedOnly);
    statute.classList.toggle("fr-syntax-hidden",!syntaxVisible);
    const exportButton=button("",actions,()=>exportPacket(g));
    exportButton.title=t("导出本条","Export this article");
    exportButton.setAttribute("aria-label",exportButton.title);
    exportButton.innerHTML='<svg aria-hidden="true" viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3v11m-4-4 4 4 4-4M5 16v4h14v-4"/></svg>';
    const statusLine=compactValidity(articleStatus,g.provisionValidity || g.editionValidity,
      {edition:g.location.edition,provision:true,retained:g.provisionValidity ? null : g.provisionRetention});
    if (g.source?.reconstruction) {
      const {program,amendment}=g.source.reconstruction;
      const replay=link(t("重建正文依据","Reconstructed text provenance"),program,statusLine);
      replay.title=t("由固定原文与修正案逐次重建，不是独立发布的整合文本",
        "Reconstructed from pinned base text and amendments, not a separately published consolidation");
      const decision=link(t("对应修正案","Corresponding amendment"),amendment,statusLine);
      decision.title=t("重建所用修正案，不是该版逐条正文","Amendment used for reconstruction, not this edition's full text");
    } else if (g.source?.url || g.source?.file) {
      const original=g.source.url ? el("a",t("固定版原文","Pinned text"),statusLine) :
        link(t("固定版原文","Pinned text"),g.source.file,statusLine);
      if (g.source.url) original.href=g.source.url;
      original.title=t("核对引文所用版本，不是效力依据","Text used for quotation checking, not evidence of legal validity");
    }
    for (const v of g.provisionValidityDetails||[]) {
      compactValidity(articleStatus,v,{provision:true,path:v.path.join(".")});
    }
    const isNorm = objectView === "norm";
    if (!g.source) {
      el("p", t("该版本暂无经校验原文。", "No verified source text for this edition."), statute);
    } else {
      for (const p of g.source.paragraphs) {
        const chars = [...p.text], line = el("p", null, statute);
        const syntaxRows=!isNorm ? (g.syntaxRows||[]).filter(r=>r.source.paragraph===p.number) : [];
        const syntaxChunks=[];
        line.dataset.paragraph=p.number;
        line.className = "fr-text fr-paragraph";
        line.dataset.number=t("第","¶ ")+p.number+t("款","");
        const terms = [];
        for (const reading of (isNorm ? (g.norms || []) : g.readings)) {
          for (const span of [...reading.anchors, ...(reading.modelReview && !reading.component ? [reading.modelReview] : [])]) {
            if (span.paragraph !== p.number || chars.slice(span.start, span.end).join("") !== span.term) continue;
            terms.push({span,reading});
          }
        }
        const inlineRefs=new Map(), switches=new Map(), syntaxControls=new Map();
        const treeText=node=>typeof node?.text==="string" ? node.text :
          Array.isArray(node?.children) ? node.children.map(treeText).join("") : "";
        for (const row of syntaxRows) {
          const [base,limit]=row.paragraphSpan;
          const span=row.syntaxSwitchSpan;
          if(Array.isArray(span) && span.length===2 && span.every(Number.isInteger)){
            const [start,end]=span, at=base+end;
            const original=chars.slice(base,limit).join("");
            const alternatives=(Array.isArray(row.syntaxChoices)?row.syntaxChoices:[])
              .filter(choice=>typeof choice?.id==="string" && choice.id && typeof choice.label==="string" &&
                choice.label && choice.tree && treeText(choice.tree)===original);
            if(start>=0 && start<end && at<=limit && limit<=chars.length && alternatives.length &&
                /^\p{P}+$/u.test(chars.slice(base+start,at).join(""))){
              if(!switches.has(at)) switches.set(at,[]);
              switches.get(at).push({row,alternatives});
            }
          }
          for (const ref of row.fieldUses||[]) {
            const citing=ref.citingSpan;
            if (!Array.isArray(citing) || citing.length!==2 || !citing.every(Number.isInteger)) continue;
            const [start,end]=citing;
            if (start<0 || start>=end || base+end>limit || base+end>chars.length || !ref.target || typeof ref.readingId!=="string" || !ref.readingId) continue;
            const at=base+end;
            if (!inlineRefs.has(at)) inlineRefs.set(at,[]);
            inlineRefs.get(at).push(ref);
          }
        }
        const putAnnotations=(at)=>{
          for(const {row,alternatives} of switches.get(at)||[]){
            const picker=el("select",null,line);
            picker.className="fr-syntax-choice";
            picker.setAttribute("aria-label",t("切换此句的句法分析","Switch this sentence’s syntax analysis"));
            picker.title=picker.getAttribute("aria-label");
            picker.addEventListener("click",event=>event.stopPropagation());
            [t("主分析","Main analysis"),...alternatives.map(choice=>choice.label)].forEach((label,index)=>{
              el("option",label,picker).value=String(index);
            });
            syntaxControls.set(row,{select:picker,alternatives});
          }
          for(const {target,readingId,readingLabel} of inlineRefs.get(at)||[]){
            const name=data.groups.find(h=>h.location.law===target.law)?.lawTitle||target.law;
            const marker=el("sup","※",line);
            marker.className="fr-syntax-ref";
            marker.hidden=true;
            marker.dataset.readingId=readingId;
            marker.tabIndex=0;
            marker.title=t("引用：","Reference: ")+[name,target.edition,target.article,target.paragraph,target.quotation,readingLabel]
              .filter(x=>x!==null&&x!==undefined&&x!=="").join(" · ");
            marker.setAttribute("aria-label",marker.title);
          }
        };
        const cuts=[...new Set([0,chars.length,...inlineRefs.keys(),...switches.keys(),...terms.flatMap(e=>[e.span.start,e.span.end])])].sort((a,b)=>a-b);
        const sentenceEnds=new Map();
        for(const row of syntaxRows){
          const last=row.tokens?.at(-1), root=row.tree;
          if(root?.role!=="sentence" || !root.reviewKey || !last) continue;
          const [lo,hi]=last.span;
          const [start,end]=row.paragraphSpan;
          if (start+hi!==end || !/^\p{P}+$/u.test(chars.slice(start+lo,end).join(""))) continue;
          const candidate=g.syntaxNodeReadings?.find(r=>r.declaration===root.reviewKey);
          if (candidate) sentenceEnds.set(end,{start:start+lo,row,candidate});
        }
        const shownAlternatives=new Set();
        const putMarker = (text, entry, fragment, alternate) => {
          const {span,reading}=entry;
          const found=sentenceEnds.get(span.end);
          const sentence=found && found.start===span.start && reading.component?.category==="punctuation" ? found : null;
          const marker=button(text,line,()=>{
            if (sentence) show(g,[],marker,{label:t("句子","Sentence"),description:sentence.row.tree.description,
              reviewKey:sentence.row.tree.reviewKey,text:sentence.row.source.quotation});
            else show(g,[entry],marker);
          });
          marker.className="fr-term";
          if (sentence) {
            marker.dataset.sentenceReview=sentence.row.tree.reviewKey;
            marker.dataset.baseLabel=t("打开整句复核","Review this sentence");
          }
          marker.dataset.points=(sentence ? sentence.candidate.anchors[0]?.pointId : span.pointId)||"";
          marker.dataset.declaration=reading.declaration;
          marker.dataset.kind=["whole-model","norm-record"].includes(span.category)?"whole-model":span.category;
          if (reading.alternatives?.length) {
            marker.dataset.interpretations=String(reading.alternatives.length);
            marker.title=t("有"+reading.alternatives.length+"种候选解释",
              reading.alternatives.length+" candidate interpretations");
            marker.setAttribute("aria-label",text+" · "+marker.title);
            const badge=el("sup",null,marker);
            badge.className="fr-interpretation-count";
            badge.dataset.badge=marker.dataset.interpretations;
            badge.setAttribute("aria-hidden","true");
          }
          marker.setAttribute("aria-pressed","false");
          if (alternate) {
            marker.classList.add("fr-overlap");
            marker.dataset.badge=alternate;
            marker.dataset.baseLabel=t("定位重叠，待复核","Overlapping source anchor; review needed")+" · "+fragment+" · "+reading.declaration;
          }
          return marker;
        };
        for(let i=0;i+1<cuts.length;i++){
          const start=cuts[i],end=cuts[i+1],term=chars.slice(start,end).join("");
          const entries=terms.filter(e=>e.span.start<=start && e.span.end>=end).sort((a,b)=>
            Number(["whole-model","norm-record"].includes(a.span.category))-Number(["whole-model","norm-record"].includes(b.span.category)) ||
            (a.span.end-a.span.start)-(b.span.end-b.span.start));
          if (!entries.length) {
            const text=document.createTextNode(term);
            const host=syntaxRows.length ? el("span",null,line) : line;
            host.append(text);
            if(syntaxRows.length) {
              host.dataset.sourceStart=String(start); host.dataset.sourceEnd=String(end);
              syntaxChunks.push({text,start,end});
            }
            putAnnotations(end);
            continue;
          }
          const primary=entries[0];
          const marker=putMarker(term,primary,term);
          if(syntaxRows.length) {
            marker.dataset.sourceStart=String(start); marker.dataset.sourceEnd=String(end);
            syntaxChunks.push({text:marker.firstChild,start,end});
          }
          for (const entry of entries.slice(1)) {
            if (entry.reading===primary.reading || shownAlternatives.has(entry.reading)) continue;
            shownAlternatives.add(entry.reading);
            const objectIndex=(isNorm?(g.norms||[]):g.readings).indexOf(entry.reading)+1;
            putMarker("",entry,entry.span.term,(isNorm?"N":"M")+objectIndex);
          }
          putAnnotations(end);
        }
        if(syntaxRows.length) annotateSyntax(line,syntaxChunks,syntaxRows,syntaxControls,(node,path)=>{
          if (!node) { show(g,[],null); return; }
          // AI: Selecting a phrase never falls through to the models of descendant terms.
          show(g,[],path,{label:node.label,description:node.description,reviewKey:node.reviewKey,
            text:chars.slice(node.start,node.end).join("")});
        });
        for (const item of p.items || []) el("p",item,statute).className="fr-text fr-list-item";
      }
    }
    markLocalDisagreements(g);
    show(g, [], null);
  }
  function clearSelection(event) {
    if (event.target !== models && event.target !== statute && !event.target.classList.contains("fr-text")) return;
    if (!statute.querySelector('.fr-term[aria-pressed="true"],.fr-syntax-line.fr-syntax-current') ||
        window.getSelection()?.toString()) return;
    const group = data.groups[Number(select.value || 0)];
    if (group) show(group, [], null);
  }
  statute.addEventListener("click", clearSelection);
  models.addEventListener("click", clearSelection);
  const hasNorm = data.conclusionsStatus === "verified-artifact";
  $("review-scope").textContent = hasNorm ? t("含生成的 NormVerify 证据。", "Includes generated NormVerify evidence.") :
    t("本页只标记有模型证据的词项；未标记不等于未建模。复核题包是草稿，意见不会提交到正式队列。", "Only terms linked to model evidence are marked; unmarked text may still be modeled. Draft reviews are not sent to the official queue.");
  const indexLaws=new Map();
  for (const [i,g] of data.groups.entries()) {
    const l = g.location;
    const name = g.lawTitle || l.law;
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
