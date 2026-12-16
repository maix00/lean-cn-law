import CnLaw.Syntax.Projection
import CnLawNormVerify.Discovery
import CnLaw.Syntax.Article
import CnLaw.Kernel.OrganizationIdentity
import CnLawNormVerify.Comparison

/-! Read exclusively from the same compiled attributes used by NormVerify.
    This module does not import any particular law or construct a new Reading. -/
open Lean CnLaw CnLaw.LawSource CnLaw.LegalModel CnLaw.Interpretation

private def sourceJson (s : SourceText) : Json :=
  let p := s.provision
  let (registration, law) := match p.law with
    | .registered id => ("registered", id)
    | .pending key _ => ("pending", key)
  Json.mkObj [("registration", toJson registration), ("law", toJson law),
    ("edition", toJson p.edition), ("article", articleJson p.article),
    ("suffix", articleSuffixJson p.article), ("paragraph", toJson p.paragraph),
    ("quotation", toJson s.quotation)]

private def methodLabel : Method → String
  | .literal => "literal"
  | .systematic => "systematic"
  | .purposive => "purposive"
  | .historical => "historical"
  | .constitutional => "constitutional"
  | .custom label => label

private def scopeEffectLabel : ScopeEffect → String
  | .restricted => "restricted"
  | .expanded => "expanded"
  | .unchanged => "unchanged"

private def authoredFieldLabel : ReviewAuthoredField → String
  | .conclusion => "conclusion"
  | .scopeNote => "scopeNote"
  | .scopeFacets => "scopeFacets"
  | .methods => "methods"
  | .scopeEffect => "scopeEffect"
  | .assumptions => "assumptions"
  | .externalFacts => "externalFacts"

private def candidateStatusLabel : CandidateStatus → String
  | .activeAuthoritative => "activeAuthoritative"
  | .admissibleOpen => "admissibleOpen"
  | .unverified => "unverified"
  | .supersededByAuthority => "supersededByAuthority"
  | .counterfactual => "counterfactual"

private def scopeFacetJson (field : ReviewScopeFacet) : Json :=
  Json.mkObj [("label", toJson field.label), ("description", toJson field.description)]

private def roleLabel : SupportRole → String
  | .relatedProvision => "relatedProvision"
  | .companionNorm => "companionNorm"
  | .authoritativeInterpretation => "authoritativeInterpretation"
  | .historicalText => "historicalText"

/-- AI: Remove applied projection lambdas from presentation without unfolding
the referenced legal definitions. Bound the traversal independently of Lean reduction. -/
private def reviewBeta (expr : Expr) : Expr := Id.run do
  let mut current := expr
  for _ in [:8] do
    let next := current.replace fun e =>
      if e.isApp && e.getAppFn.isLambda then some e.headBeta else none
    if next == current then break
    current := next
  return current

private def prettyTerm (e : Expr) : MetaM String := do
  return (← Meta.ppExpr (reviewBeta e)).pretty

/-- A bounded, presentation-only view of a checked Lean expression.
    Field names come from structure metadata and values from kernel projections. -/
private def reviewShape : Nat → Expr → MetaM Json
  | 0, _ => pure Json.null
  | depth + 1, value => do
    if value.isLit || (← Meta.isProof value) then return Json.null
    let ty ← Meta.inferType value
    let normalized ← Meta.whnf ty
    let env ← getEnv
    if let some name := normalized.getAppFn.constName? then
      if let some info := getStructureInfo? env name then
        let mut fields := #[]
        for idx in [:info.fieldNames.size] do
          let projection := Expr.proj name idx value
          if ← Meta.isProof projection then continue
          let projectionType ← Meta.inferType projection
          let nested ← reviewShape depth projection
          let argument ← Meta.reduceProj? projection
          let displayed ← if nested == Json.null then Meta.whnf projection
            else pure (argument.getD projection)
          fields := fields.push <| Json.mkObj [
            ("name", toJson info.fieldNames[idx]!.toString),
            ("type", toJson (← prettyTerm projectionType)),
            ("value", toJson (← prettyTerm displayed)),
            ("projection", nested)]
        if !fields.isEmpty then
          return Json.mkObj [("kind", toJson ("structure" : String)), ("fields", toJson fields)]
    let isProposition ← Meta.isProp value
    let signature ← if isProposition then Meta.whnf value else pure normalized
    if !signature.isForall then return Json.null
    Meta.forallTelescopeReducing signature fun params result => do
      let binders ← params.mapM fun param => do
        let decl ← param.fvarId!.getDecl
        pure <| Json.mkObj [("name", toJson (← prettyTerm param)),
          ("type", toJson (← prettyTerm decl.type)), ("premise", toJson (← Meta.isProp decl.type))]
      pure <| Json.mkObj [("kind", toJson (if isProposition then "proposition" else "function")),
        ("binders", toJson binders), ("result", toJson (← prettyTerm result))]

/-- Describe an elaborated value without unfolding proof terms or walking deeper
    than two record levels. The front end opens only the first level initially. -/
def reviewValueProjection (value : Expr) : MetaM Json :=
  reviewShape 2 value

private unsafe def exportReading (value : Expr) (module : Name) (decl : Name)
    (modelType : Expr) : MetaM Json := do
  let term ← Meta.mkAppM ``LegalModel.reading #[value]
  let reading ← Meta.evalExpr (Reading SourceText) (← Meta.inferType term) term
  let typeDoc ← Meta.ppExpr modelType
  let candidateType ← Meta.whnf modelType
  let candidateContext : Option String ←
    if candidateType.isAppOf ``CnLaw.Interpretation.Candidate then do
      let doc ← Meta.ppExpr candidateType.getAppArgs[0]!
      pure (some doc.pretty)
    else pure none
  let expected ← Meta.mkAppM ``LegalModel.expected #[value]
  let status : Option String ←
    if candidateType.isAppOf ``Candidate then do
      let expr ← Meta.mkAppM ``Candidate.status #[expected]
      pure (some (candidateStatusLabel (← Meta.evalExpr CandidateStatus (mkConst ``CandidateStatus) expr)))
    else pure none
  let readingId : Option String ←
    if candidateType.isAppOf ``Candidate then do
      let expr ← Meta.mkAppM ``Candidate.id #[expected]
      pure (some (← Meta.evalExpr String (mkConst ``String) expr))
    else pure none
  let expectedDoc ← Meta.ppExpr (← Meta.whnf expected)
  let question := s!"固定版原文是否支持现有读法「{reading.conclusion}」？请核对判断范围及适用条件。"
  return Json.mkObj ([
    ("kind", toJson ("reading" : String)), ("module", toJson module.toString),
    ("declaration", toJson decl.toString), ("source", sourceJson reading.source),
    ("conclusion", toJson reading.conclusion), ("scopeNote", toJson reading.scopeNote),
    ("scopeEffect", toJson (reading.scopeEffect.map scopeEffectLabel)), ("candidateStatus", toJson status),
    ("aiFields", toJson (reading.aiFields.map authoredFieldLabel)),
    ("supporting", toJson (reading.supporting.map (fun basis => sourceJson basis.source))),
    ("methods", toJson (reading.methods.map methodLabel)),
    ("assumptions", toJson reading.assumptions),
    ("externalFacts", toJson reading.externalFacts),
    ("supportingDetails", toJson (reading.supporting.map fun basis => Json.mkObj [
      ("source", sourceJson basis.source), ("role", toJson (roleLabel basis.role)),
      ("scopeNote", toJson basis.scopeNote)])),
    ("type", toJson typeDoc.pretty), ("candidateContextType", toJson candidateContext), ("expectedExpression", toJson expectedDoc.pretty),
    ("reviewProjection", ← reviewValueProjection expected),
    ("reviewQuestion", toJson question)] ++
    (readingId.toList.map fun id => ("readingId", toJson id)))

private unsafe def mappingEntriesJson (decl : Name) : MetaM (List Json) := do
  let mut entries ← Meta.mkAppM ``LegalModel.EnumerationMapping.entries #[mkConst decl]
  let mut rows := []
  repeat
    let entryList ← Meta.whnf entries
    if entryList.isAppOf ``List.nil then break
    unless entryList.isAppOf ``List.cons do
      throwError "mapping entries did not reduce: {decl}"
    let entry ← Meta.whnf entryList.getAppArgs[1]!
    unless entry.isAppOf ``Prod.mk do
      throwError "mapping entry is not a pair: {decl}"
    let term ← Meta.evalExpr String (mkConst ``String) entry.getAppArgs[2]!
    let mut values := entry.getAppArgs[3]!
    let mut rendered := []
    repeat
      let valueList ← Meta.whnf values
      if valueList.isAppOf ``List.nil then break
      unless valueList.isAppOf ``List.cons do
        throwError "mapped values did not reduce: {decl}"
      let value := valueList.getAppArgs[1]!
      let pretty ← withOptions (fun o => o.setBool `pp.fullNames true) (Meta.ppExpr value)
      rendered := pretty.pretty :: rendered
      values := valueList.getAppArgs[2]!
    rows := Json.mkObj [("term", toJson term), ("values", toJson rendered.reverse)] :: rows
    entries := entryList.getAppArgs[2]!
  return rows.reverse

private unsafe def subjectEvidence (module decl : Name) (ty : Expr) : MetaM Unit := do
  unless ty.isAppOf ``LegalModel.EnumerationProjection do return
  let some name := ty.getAppArgs.back?.bind Expr.constName? | return
  let focusExpr ← Meta.mkAppM ``LegalModel.EnumerationProjection.focus #[mkConst decl]
  let .subject statement ← Meta.evalExpr LegalModel.EnumerationFocus (← Meta.inferType focusExpr) focusExpr
    | return
  if statement.isEmpty then return
  let b ← Meta.mkAppM ``LegalModel.reading #[mkConst name]
  let reading ← Meta.evalExpr (Reading SourceText) (← Meta.inferType b) b
  let expected ← Meta.mkAppM ``LegalModel.expected #[mkConst name]
  let decoder ← Meta.mkAppM ``LegalModel.EnumerationProjection.decode #[mkConst decl]
  for clause in reading.source.quotation.splitOn "。" do
    let [left, right] := clause.splitOn statement | continue
    if !right.trimAscii.isEmpty || left.trimAscii.isEmpty then continue
    let subject := left.trimAscii.toString
    let decoded := mkApp decoder (mkStrLit subject)
    let expectedSome ← Meta.mkAppM ``Option.some #[expected]
    let eq ← Meta.mkAppM ``Eq #[decoded, expectedSome]
    let some accepted ← observing? (do
      let inst ← Meta.synthInstance (mkApp (mkConst ``Decidable) eq)
      Meta.evalExpr Bool (mkConst ``Bool) (mkApp2 (mkConst ``decide) eq inst)) | continue
    if accepted then
      let row := Json.mkObj [("kind",toJson ("subjectProjection" : String)),
        ("module",toJson module.toString),("declaration",toJson decl.toString),
        ("target",toJson name.toString),("subject",toJson subject),("statement",toJson statement)]
      IO.println ("REVIEW EVIDENCE " ++ row.compress)
/-- Preserve the exact proposition carried by each proof-backed example. -/
private unsafe def reviewExamplesJson (input : Expr) : MetaM (List Json) := do
  let mut pending := input
  let mut rows := []
  repeat
    let list ← Meta.whnf pending
    if list.isAppOf ``List.nil then break
    unless list.isAppOf ``List.cons do
      throwError "review example list did not reduce"
    let exampleTerm := list.getAppArgs[1]!
    let label ← Meta.mkAppM ``LegalModel.ReviewExample.summary #[exampleTerm]
    let summary ← Meta.evalExpr String (mkConst ``String) label
    let statement ← Meta.mkAppM ``LegalModel.ReviewExample.statement #[exampleTerm]
    let doc ← Meta.ppExpr (← Meta.whnf statement)
    rows := Json.mkObj [("summary", toJson summary), ("statement", toJson doc.pretty)] :: rows
    pending := list.getAppArgs[2]!
  return rows.reverse

/-- AI: Read the shared classification of the elaborated Lean type. For a query
function prefer its exact result type; don't classify unregistered shapes by spelling. -/
private unsafe def typedReviewDomain (ty : Expr) : MetaM (Option Json) := do
  let resolve (type : Expr) (mode : Option (String × String) := none)
      (setOnly : Bool := false) : MetaM (Option Json) := do
    try
      let evidence ← Meta.synthInstance (mkApp (mkConst ``CnLaw.Syntax.ReviewDomain) type)
      let get (field : Name) : MetaM Expr :=
        Meta.whnf (mkApp2 (mkConst field) type evidence)
      let string (field : Name) : MetaM String :=
        do Meta.evalExpr String (mkConst ``String) (← get field)
      let form ← get ``CnLaw.Syntax.ReviewDomain.form
      let form ← Meta.evalExpr (Option CnLaw.Syntax.ReviewForm) (← Meta.inferType form) form
      if setOnly && form != some .set then return none
      let key ← string ``CnLaw.Syntax.ReviewDomain.key
      let zh ← string ``CnLaw.Syntax.ReviewDomain.label
      let en ← string ``CnLaw.Syntax.ReviewDomain.labelEn
      let names := mode <|> form.map CnLaw.Syntax.ReviewForm.labels
      return some (Json.mkObj [("key", toJson key), ("zh", toJson zh), ("en", toJson en),
        ("form", toJson (names.map fun (zh, en) => Json.mkObj [("zh", toJson zh), ("en", toJson en)]))])
    catch _ => return none
  if let some direct ← resolve ty then return some direct
  Meta.forallTelescope ty fun inputs result => do
    if let some direct ← resolve result then return some direct
    if result.isAppOfArity ``Option 1 then
      return ← resolve result.getAppArgs[0]! (some ("集合（可能未取得）", "Set (may be unavailable)")) true
    if result == mkSort .zero then
      if let some last := inputs.back? then
        return ← resolve (← Meta.inferType last) (some ("集合判定", "Predicate on a set")) true
    return none

/-- Explicit review hints carry typed Lean values. A clause's display type
    excludes its supplied context but keeps the date coordinate. -/
private unsafe def explicitReviewType (fields : Array Expr) (unwrapLegal := false) : MetaM (Option Json) := do
  let actual (value : Expr) : MetaM Expr := do
    if unwrapLegal && (← Meta.whnf (← Meta.inferType value)).isAppOf ``LegalModel then
      Meta.mkAppM ``LegalModel.expected #[value]
    else pure value
  let emit (kind : String) (value : Expr) (parameters : List String := [])
      (examples : List Json := []) (forAlternatives : Bool := false) : MetaM Json := do
    let ty ← Meta.inferType value
    let domain ← typedReviewDomain ty
    pure <| Json.mkObj [("kind", toJson kind), ("type", toJson (← prettyTerm ty)),
      ("domain", toJson domain),
      ("value", toJson (← prettyTerm value)), ("parameters", toJson parameters),
      ("examples", toJson examples), ("projection", ← reviewValueProjection value),
      ("appliesToAlternatives", toJson forAlternatives)]
  let emitPolymorphic (name : Name) (examples : List Json := [])
      (forAlternatives : Bool := false) : MetaM Json := do
    let info ← getConstInfo name
    let constant := mkConst name (info.levelParams.map Level.param)
    if let .forallE binder domain _ _ := info.type then
      if domain.isSort then
        let applied ← Meta.withLocalDeclD binder domain fun t => do
          let value ← actual (mkApp constant t)
          if (← Meta.whnf (← Meta.inferType value)).isForall then
            return none
          let input := binder.toString ++ " : " ++ (← Meta.ppExpr domain).pretty
          return some (← emit "term" value [input] examples forAlternatives)
        if let some row := applied then return row
    emit "term" (← actual constant) [] examples forAlternatives
  let mut types : Array Json := #[]
  for field in fields do
    if (← Meta.inferType field).isConstOf ``LegalModel.ReviewTypeBinding then
      let evidence ← Meta.whnf field
      let args := evidence.getAppArgs
      let row ←
        if evidence.isAppOf ``LegalModel.ReviewTypeBinding.term then do
          let value := args.back!
          emit "term" value
        else if evidence.isAppOf `CnLaw.LegalModel.ReviewTypeBinding.reducedTerm then do
          emit "term" (← Meta.whnf args.back!)
        else if evidence.isAppOf `CnLaw.LegalModel.ReviewTypeBinding.termAtType ||
            evidence.isAppOf `CnLaw.LegalModel.ReviewTypeBinding.reducedTermAtType then do
          let value := args.back!
          let .forallE binder domain _ _ ← Meta.whnf (← Meta.inferType value)
            | throwError "inline temporal review value must accept an instant type"
          unless domain.isSort do throwError "inline temporal review binder is not a type"
          Meta.withLocalDeclD binder domain fun instantType => do
            let input := binder.toString ++ " : " ++ (← Meta.ppExpr domain).pretty
            let result := reviewBeta (mkApp value instantType)
            let result ← if evidence.isAppOf `CnLaw.LegalModel.ReviewTypeBinding.reducedTermAtType then
              Meta.whnf result else pure result
            emit "term" result [input]
        else if evidence.isAppOf ``LegalModel.ReviewTypeBinding.polymorphicTerm then do
          let name ← Meta.evalExpr Name (mkConst ``Name) args.back!
          emitPolymorphic name
        else if evidence.isAppOf `CnLaw.LegalModel.ReviewTypeBinding.polymorphicTermWithExamples then do
          let name ← Meta.evalExpr Name (mkConst ``Name) args[0]!
          emitPolymorphic name (← reviewExamplesJson args.back!)
        else if evidence.isAppOf `CnLaw.LegalModel.ReviewTypeBinding.alternativePolymorphicTerm then do
          let name ← Meta.evalExpr Name (mkConst ``Name) args.back!
          emitPolymorphic name [] true
        else if evidence.isAppOf ``LegalModel.ReviewTypeBinding.termWithExamples then do
          let value := args[1]!
          emit "term" value []
            (← reviewExamplesJson args.back!)
        else if evidence.isAppOf ``LegalModel.ReviewTypeBinding.termInContext then do
          Meta.lambdaTelescope args.back! fun params body => do
            let inputs ← params.toList.mapM fun param => do
              let decl ← param.fvarId!.getDecl
              let rendered ← Meta.ppExpr decl.type
              pure (decl.userName.toString ++ " : " ++ rendered.pretty)
            emit "term" body inputs
        else if evidence.isAppOf ``LegalModel.ReviewTypeBinding.referent then do
          Meta.withLocalDeclD `context args[0]! fun ctx => do
            let value := mkApp args.back! ctx
            let input := "context : " ++ (← Meta.ppExpr args[0]!).pretty
            emit "term" value [input]
        else if evidence.isAppOf ``LegalModel.ReviewTypeBinding.clauseEnd then do
          let holdsAt := args.back!
          let .forallE _ domain body _ ← Meta.inferType holdsAt
            | throwError "Clause type must have a context argument"
          if body.hasLooseBVars then
            throwError "Clause type must not depend on the context argument"
          Meta.withLocalDeclD `context domain fun ctx => do
            let input := "context : " ++ (← Meta.ppExpr domain).pretty
            emit "clause" (mkApp holdsAt ctx) [input]
        else
          throwError "Unknown review type binding"
      types := types.push row
  match types.toList with
  | [] => return none
  | [ty] => return some ty
  | _ => throwError "Multiple explicit review types at the same source component"

private unsafe def orderedSourceMappingJson (module decl : Name) : MetaM (List Json) := do
  let mut xs ← Meta.mkAppM ``LegalModel.OrderedSourceMapping.components #[mkConst decl]
  let mut rows := []
  repeat
    let list ← Meta.whnf xs
    if list.isAppOf ``List.nil then break
    unless list.isAppOf ``List.cons do
      throwError "ordered source components did not reduce: {decl}"
    let c := list.getAppArgs[1]!
    let str (projection : Name) : MetaM String := do
      let v ← Meta.mkAppM projection #[c]
      Meta.evalExpr String (mkConst ``String) v
    let facets ← Meta.mkAppM ``LegalModel.SourceComponent.scopeFacets #[c]
    let fieldScopes ← Meta.evalExpr (List ReviewScopeFacet) (← Meta.inferType facets) facets
    let authoredExpr ← Meta.mkAppM ``LegalModel.SourceComponent.aiFields #[c]
    let authored ← Meta.evalExpr (List ReviewAuthoredField) (← Meta.inferType authoredExpr) authoredExpr
    let term ← str ``LegalModel.SourceComponent.text
    let category ← str ``LegalModel.SourceComponent.category
    let explanation ← str ``LegalModel.SourceComponent.explanation
    let v ← Meta.mkAppM ``LegalModel.SourceComponent.value #[c]
    let typeDoc ← Meta.ppExpr (← Meta.inferType v)
    let reduced ← Meta.whnf v
    let valueDoc ← withOptions (fun o => o.setBool `pp.fullNames true) (Meta.ppExpr reduced)
    let mut objectTypes : List String := []
    let mut definitions : List Name := []
    let mut optionRefs : List String := []
    let env ← getEnv
    let constructorFields (e : Expr) : Array Expr := Id.run do
      if let some ctor := e.getAppFn.constName? then
        if let some (.ctorInfo info) := env.find? ctor then
          return e.getAppArgs.extract info.numParams (info.numParams + info.numFields)
      return #[]
    let fields := constructorFields reduced
    let nested := fields.flatMap constructorFields
    let reviewType ← explicitReviewType fields
    -- A single constructed payload can be unwrapped for display. In all
    -- cases retain only types checked by Lean, not declaration-name strings.
    let displayFields := if fields.size == 1 && !nested.isEmpty then nested else fields ++ nested
    for field in displayFields do
      if !(← Meta.isProof field) then
        let ty ← Meta.inferType field
        let fieldType ← Meta.ppExpr ty
        unless objectTypes.contains fieldType.pretty do
          objectTypes := objectTypes ++ [fieldType.pretty]
        for ref in ty.getUsedConstants ++ field.getUsedConstants do
          unless definitions.contains ref do definitions := definitions ++ [ref]
    for field in fields do
      let modelType ← Meta.whnf (← Meta.inferType field)
      if modelType.isAppOf ``LegalModel then
        let candidateType ← Meta.whnf modelType.getAppArgs[0]!
        if candidateType.isAppOf ``CnLaw.Interpretation.Candidate then
          let v ← Meta.mkAppM ``LegalModel.expected #[field]
          let key ← Meta.mkAppM ``CnLaw.Interpretation.Candidate.id #[v]
          let candidateId ← Meta.evalExpr String (mkConst ``String) key
          let known := field.constName?
          if let some ref := known then
            if modelTag.hasTag env ref then
              optionRefs := optionRefs ++ [ref.toString]
              continue
          let ref := known.getD (.str decl candidateId)
          let row ← exportReading field module ref modelType.getAppArgs[0]!
          IO.println ("REVIEW EVIDENCE " ++ row.compress)
          optionRefs := optionRefs ++ [ref.toString]
    let mut definitionRows : List Json := []
    for ref in definitions do
      if let some ix := env.getModuleIdxFor? ref then
        let home := env.header.moduleNames[ix]!.toString
        let note := auxiliaryTag.getParam? env ref
        if home.startsWith "CnLaw.Kernel." || home.startsWith "CnLaw.Syntax." || note.isSome then
          definitionRows := definitionRows ++ [Json.mkObj [
            ("declaration", toJson ref.toString), ("module", toJson home),
            ("auxiliary", toJson note)]]
    rows := Json.mkObj [("term", toJson term), ("category", toJson category),
      ("explanation", toJson explanation), ("valueType", toJson typeDoc.pretty), ("reviewType", toJson reviewType),
      ("objectTypes", toJson objectTypes), ("objectDefinitions", toJson definitionRows),
      ("scopeFacets", toJson (fieldScopes.map scopeFacetJson)),
      ("aiFields", toJson (authored.map authoredFieldLabel)),
      ("interpretationOptions", toJson optionRefs), ("values", toJson [valueDoc.pretty])] :: rows
    xs := list.getAppArgs[2]!
  return rows.reverse

/-- Discover all marked direct readings and text mappings in the imported
    environment. The caller obtains its import inventory from the registry. -/
private def phraseLabel : CnLaw.Syntax.PhraseKind → String
  | .sentence => "sentence"
  | .predicate => "predicate"
  | .modifier => "modifier"
  | .coordination => "coordination"
  | .nominal => "nominal"

mutual
  private unsafe def syntaxTreeJson : CnLaw.Syntax.Tree → MetaM Json
    | .word text slot => pure <| Json.mkObj
        [("text", toJson text), ("slot", toJson (slot.map Name.toString))]
    | .phrase kind first rest review => do
      let typeBinding : Option Json ← match review.bind (·.model) with
        | none => pure none
        | some name => do
          let binding := mkApp (mkConst ``LegalModel.ReviewTypeBinding.polymorphicTerm) (toExpr name)
          explicitReviewType #[binding] (unwrapLegal := true)
      let examples ← (review.map (·.examples)).getD [] |>.mapM fun (summary, proof) => do
        let info ← getConstInfo proof
        unless (← Meta.isProp info.type) do throwError "syntax example {proof} must prove a proposition"
        pure <| Json.mkObj [("summary", toJson summary), ("statement", toJson (← prettyTerm info.type))]
      let firstJson ← syntaxTreeJson first
      let tail ← syntaxTreeListJson rest
      pure <| Json.mkObj
        [("role", toJson (phraseLabel kind)), ("description", toJson (review.map (·.description))),
         ("model", toJson typeBinding), ("examples", toJson examples),
         ("scope", toJson ((review.map (·.scope)).getD [])), ("children", Json.arr ((firstJson :: tail).toArray))]
  private unsafe def syntaxTreeListJson : List CnLaw.Syntax.Tree → MetaM (List Json)
    | [] => pure []
    | first :: rest => do return (← syntaxTreeJson first) :: (← syntaxTreeListJson rest)
end

private def fieldUseJson (r : CnLaw.Syntax.FieldUseSource) : Json :=
  let policy := match r.policy with
    | .sameEdition => "sameEdition"
    | .fixed _ => "fixed"
  Json.mkObj [("citing", sourceJson r.citing), ("target", sourceJson r.target),
    ("field", toJson r.field.toString), ("policy", toJson policy),
    ("citingSpan", toJson (r.citingSpan.map fun (start, stop) => [start, stop])),
    ("readingId", toJson r.readingId), ("readingLabel", toJson r.readingLabel)]

private unsafe def articleSentenceJson (s : CnLaw.Syntax.SentenceProjection) : MetaM Json := do
  let tokens := s.tree.tokenSyntax.map fun token =>
    Json.mkObj [("span", toJson [token.span.1, token.span.2]),
      ("roles", toJson (token.path.map fun role =>
        let (zh, en) := role.reviewLabel
        Json.mkObj [("key", toJson (phraseLabel role)), ("zh", toJson zh), ("en", toJson en)]))]
  pure <| Json.mkObj [("key", toJson s.key.toString), ("source", sourceJson s.source),
    ("tree", ← syntaxTreeJson s.tree), ("tokens", toJson tokens),
    ("fieldUses", toJson (s.fieldUses.map fieldUseJson))]

unsafe def exportReviewEvidence (selected : Array Name := #[]) : MetaM Unit := do
  let env ← getEnv
  for i in [:env.header.moduleNames.size] do
    let module := env.header.moduleNames[i]!
    if !selected.isEmpty && !selected.contains module then continue
    for decl in CnLaw.Syntax.articleProjectionTag.ext.getModuleEntries env i do
      let entry ← Meta.evalExpr CnLaw.Syntax.ArticleProjection (mkConst ``CnLaw.Syntax.ArticleProjection)
        (mkConst decl)
      for sentence in entry.sentences do
        IO.println s!"REVIEW SYNTAX {(← articleSentenceJson sentence).compress}"
    for decl in modelTag.ext.getModuleEntries env i do
      let ty ← Meta.whnf (← getConstInfo decl).type
      if ty.isAppOf ``LegalModel then
        let row ← exportReading (mkConst decl) module decl ty.getAppArgs[0]!
        IO.println ("REVIEW EVIDENCE " ++ row.compress)
      else if ty.isAppOf ``LegalModel.Versioned then
        let mut rules ← Meta.mkAppM ``LegalModel.Versioned.rules #[mkConst decl]
        repeat
          let rule ← Meta.whnf rules
          if rule.isAppOf ``List.nil then break
          unless rule.isAppOf ``List.cons do
            throwError "versioned model rules did not reduce: {decl}"
          let args := rule.getAppArgs
          let row ← exportReading args[1]! module decl ty.getAppArgs[1]!
          IO.println ("REVIEW EVIDENCE " ++ row.compress)
          rules := args[2]!
      else if ty.isAppOf ``CnLaw.Organization.IdentityNames then
        if let some name := ty.getAppArgs.back?.bind Expr.constName? then
          let namesExpr ← Meta.mkAppM ``CnLaw.Organization.IdentityNames.names #[mkConst decl]
          let names ← Meta.evalExpr (List String) (← Meta.inferType namesExpr) namesExpr
          let composedExpr ← Meta.mkAppM ``CnLaw.Organization.IdentityNames.composedNames #[mkConst decl]
          let composed ← Meta.evalExpr (List (String × List String)) (← Meta.inferType composedExpr) composedExpr
          let expected ← Meta.mkAppM ``LegalModel.expected #[mkConst name]
          let value ← withOptions (fun o => o.setBool `pp.fullNames true) (Meta.ppExpr (← Meta.whnf expected))
          let entries := names.map fun term =>
            Json.mkObj [("term", toJson term), ("values", toJson [value.pretty]),
              ("parts", toJson ((composed.find? (fun x => x.1 == term)).map Prod.snd |>.getD []))]
          let row := Json.mkObj [("kind", toJson ("organizationNames" : String)),
            ("module", toJson module.toString), ("declaration", toJson decl.toString),
            ("target", toJson name.toString), ("terms", toJson names), ("entries", toJson entries)]
          IO.println ("REVIEW EVIDENCE " ++ row.compress)
      else if ty.isAppOf ``LegalModel.OrderedSourceMapping then
        if let some name := ty.getAppArgs[1]?.bind Expr.constName? then
          let entries ← orderedSourceMappingJson module decl
          let row := Json.mkObj [("kind", toJson ("orderedSourceMapping" : String)),
            ("module", toJson module.toString), ("declaration", toJson decl.toString),
            ("target", toJson name.toString), ("entries", toJson entries)]
          IO.println ("REVIEW EVIDENCE " ++ row.compress)
      else if ty.isAppOf ``LegalModel.EnumerationMapping then
        let target := ty.getAppArgs.back?.bind Expr.constName?
        if let some name := target then
          let termsExpr ← Meta.mkAppM ``LegalModel.EnumerationMapping.terms #[mkConst decl]
          let terms ← Meta.evalExpr (List String) (← Meta.inferType termsExpr) termsExpr
          let entries ← mappingEntriesJson decl
          let elementType ← Meta.whnf ty.getAppArgs[0]!
          let category := match elementType.getAppFn.constName?.map Name.toString with
            | some "CnLaw.Semantics.Shared.ActionVocabulary.Action" => "action"
            | some "CnLaw.Semantics.Shared.ActionManners.Manner" => "manner"
            | some "CnLaw.Organization.OrgType" => "organization"
            | _ => "mapped"
          let row := Json.mkObj [("kind",toJson ("enumerationMapping" : String)),
            ("module",toJson module.toString),("declaration",toJson decl.toString),
            ("target",toJson name.toString),("terms",toJson terms),("entries",toJson entries),
            ("category",toJson category)]
          IO.println ("REVIEW EVIDENCE " ++ row.compress)
    for decl in projectionTag.ext.getModuleEntries env i do
      subjectEvidence module decl (← Meta.whnf (← getConstInfo decl).type)

/-! Preserve the authored retained case partition before fromEditions flattens
its rules. Equal quotations or equal expected values are not retention evidence. -/
private unsafe def exportRetainedGroups (decl : Name) (value : Expr) : MetaM Unit := do
  unless value.isAppOf ``LegalModel.Versioned.fromEditions do return
  let args := value.getAppArgs
  let keysExpr ← Meta.mkAppM ``CnLaw.Edition.Family.keys #[args[4]!]
  let keys ← Meta.evalExpr (List String) (← Meta.inferType keysExpr) keysExpr
  let mut rest := args[6]!
  repeat
    let cases ← Meta.whnf rest
    if cases.isAppOf ``List.nil then break
    unless cases.isAppOf ``List.cons do return
    let caseExpr := cases.getAppArgs[1]!
    if caseExpr.isAppOf ``LegalModel.Versioned.EditionCase.retained ||
        caseExpr.isAppOf `CnLaw.LegalModel.Versioned.EditionCase.fromModel then
      let mut inputs ← Meta.mkAppM ``LegalModel.Versioned.EditionCase.inputs #[caseExpr]
      let mut versions := #[]
      repeat
        let rows ← Meta.whnf inputs
        if rows.isAppOf ``List.nil then break
        unless rows.isAppOf ``List.cons do return
        let pair ← Meta.whnf rows.getAppArgs[1]!
        unless pair.isAppOf ``Prod.mk do return
        let reading := pair.getAppArgs[2]!
        let reading ← Meta.evalExpr (Reading SourceText) (← Meta.inferType reading) reading
        versions := versions.push (sourceJson reading.source)
        inputs := rows.getAppArgs[2]!
      let row := Json.mkObj [("kind", toJson ("retained" : String)),
        ("declaration", toJson decl.toString), ("familyKeys", toJson keys),
        ("versions", toJson versions)]
      IO.println ("REVIEW RETENTION " ++ row.compress)
    rest := cases.getAppArgs[2]!

/-- Export only explicit typed retained groups and the compiled caseAt aliases.
This feed is separate from the review snapshot's legacy evidence rows. -/
unsafe def exportReviewRetention (selected : Array Name) : MetaM Unit := do
  let env ← getEnv
  for i in [:env.header.moduleNames.size] do
    let module := env.header.moduleNames[i]!
    unless selected.contains module do continue
    for decl in modelTag.ext.getModuleEntries env i do
      let some value := (← getConstInfo decl).value? | continue
      if versionedModelTag.hasTag env decl then
        exportRetainedGroups decl value
      else if value.isAppOf ``LegalModel.Versioned.caseAt then
        let some parent := value.getAppArgs[3]!.constName? | continue
        unless versionedModelTag.hasTag env parent do continue
        let row := Json.mkObj [("kind", toJson ("alias" : String)),
          ("declaration", toJson decl.toString), ("parent", toJson parent.toString)]
        IO.println ("REVIEW RETENTION " ++ row.compress)

/-- Review the stored extraction itself; the source registration is checked
    against the actual compiled statute and source fingerprint. -/
def exportReviewNorms (sourceId law edition effective digest : String) (statute : Statute)
    (fingerprint : String) (items : List Item) : IO Unit := do
  unless digest == fingerprint && CnLawNormVerify.snapshotMatchesSource
      { law := law, edition := edition, items := items } statute effective do
    throw (IO.userError s!"Unverified Norm snapshot: {sourceId}")
  let location : Loc → Json := fun loc => Json.mkObj [
      ("law", toJson loc.sec.lawId), ("article", articleJson loc.sec.articleId),
      ("suffix", articleSuffixJson loc.sec.articleId), ("paragraph", toJson loc.path)]
  for (item, idx) in items.zipIdx do
    for (rule, j) in item.rules.zipIdx do
      let row := Json.mkObj [
        ("kind", toJson ("norm" : String)), ("snapshot", toJson sourceId),
        ("law", toJson law), ("edition", toJson edition), ("fingerprint", toJson fingerprint),
        ("location", location item.loc), ("read", toJson item.read),
        ("itemOrdinal", toJson idx), ("ruleOrdinal", toJson j),
        ("fields", Json.mkObj [("kind", toJson (reprStr rule.kind)),
          ("who", toJson rule.who), ("what", toJson rule.what), ("cond", toJson rule.cond),
          ("exc", toJson rule.exc), ("when", toJson rule.when), ("amt", toJson rule.amt),
          ("scope", toJson rule.scope), ("refs", toJson (rule.refs.map location)),
          ("quote", toJson rule.quote)])]
      IO.println ("REVIEW NORM " ++ row.compress)
