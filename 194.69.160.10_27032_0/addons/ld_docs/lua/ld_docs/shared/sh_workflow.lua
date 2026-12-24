-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/shared/sh_workflow.lua
-- LD_Docs · workflow 0/1/2 steps (Submit / Approve / Reject helpers)
LD_Docs = LD_Docs or {}

--[[ GetWorkflowSteps(kindId) -> steps array ]]
function LD_Docs.GetWorkflowSteps(kindId)
	local kind = LD_Docs.GetKind(kindId)
	if not kind or not kind.workflow then return {} end
	return kind.workflow.steps or {}
end

--[[ StepIndex(kindId, stepId) -> 1-based or 0 ]]
function LD_Docs.StepIndex(kindId, stepId)
	stepId = tostring(stepId or "")
	local steps = LD_Docs.GetWorkflowSteps(kindId)
	for i, st in ipairs(steps) do
		if st.id == stepId then return i end
	end
	return 0
end

--[[ DoesApproverMatch(approverId, ply, doc) ]]
function LD_Docs.DoesApproverMatch(approverId, ply, doc)
	if LD_Docs.IsEditor(ply) then return true end
	local ap = LD_Docs.GetApprover(approverId)
	if not ap or not ap.match then return false end
	local ok = ap.match(ply, doc)
	return ok and true or false
end

--[[ CanApproveStep(ply, doc) — current pending step ]]
function LD_Docs.CanApproveStep(ply, doc)
	if not IsValid(ply) or not istable(doc) then return false end
	if LD_Docs.IsEditor(ply) then return true end
	if doc.status ~= "pending" then return false end
	local steps = LD_Docs.GetWorkflowSteps(doc.kind)
	if #steps < 1 then return false end
	local stepId = tostring(doc.workflowStep or "")
	local step
	for _, st in ipairs(steps) do
		if st.id == stepId then step = st break end
	end
	if not step then return false end
	for _, aid in ipairs(step.anyOf or {}) do
		if LD_Docs.DoesApproverMatch(aid, ply, doc) then return true end
	end
	return false
end

--[[ AppendHistory(doc, action, ply, note) ]]
function LD_Docs.AppendHistory(doc, action, ply, note)
	if not istable(doc) then return end
	doc.history = doc.history or {}
	doc.history[#doc.history + 1] = {
		at = os.time(),
		by = IsValid(ply) and (ply:SteamID64() or ply:Nick()) or "system",
		action = tostring(action or ""),
		note = tostring(note or ""),
	}
	while #doc.history > 32 do
		table.remove(doc.history, 1)
	end
end

--[[ ApplySubmit(doc, ply) -> doc|nil, err ]]
function LD_Docs.ApplySubmit(doc, ply)
	doc = LD_Docs.SanitizeDocument(doc)
	if not doc then return nil, "invalid" end
	if doc.status ~= "draft" and doc.status ~= "rejected" then
		return nil, "bad_status"
	end
	local steps = LD_Docs.GetWorkflowSteps(doc.kind)
	if #steps < 1 then
		doc.status = "approved"
		doc.workflowStep = ""
		doc.publishedAt = os.time()
		LD_Docs.AppendHistory(doc, "submit_auto", ply, "0-step publish")
	else
		doc.status = "pending"
		doc.workflowStep = steps[1].id
		LD_Docs.AppendHistory(doc, "submit", ply, "")
	end
	doc.updatedAt = os.time()
	if IsValid(ply) then doc.updatedBy = ply:Nick() end
	return doc
end

--[[ ApplyApprove(doc, ply, note) -> doc|nil, err ]]
function LD_Docs.ApplyApprove(doc, ply, note)
	doc = LD_Docs.SanitizeDocument(doc)
	if not doc then return nil, "invalid" end
	if not LD_Docs.CanApproveStep(ply, doc) then return nil, "forbidden" end
	local steps = LD_Docs.GetWorkflowSteps(doc.kind)
	local idx = LD_Docs.StepIndex(doc.kind, doc.workflowStep)
	if idx < 1 then return nil, "bad_step" end
	LD_Docs.AppendHistory(doc, "approve", ply, note)
	if idx >= #steps then
		doc.status = "approved"
		doc.workflowStep = ""
		doc.publishedAt = os.time()
	else
		doc.workflowStep = steps[idx + 1].id
		doc.status = "pending"
	end
	doc.updatedAt = os.time()
	if IsValid(ply) then doc.updatedBy = ply:Nick() end
	return doc
end

--[[ ApplyReject(doc, ply, note) -> doc|nil, err ]]
function LD_Docs.ApplyReject(doc, ply, note)
	doc = LD_Docs.SanitizeDocument(doc)
	if not doc then return nil, "invalid" end
	if not LD_Docs.CanApproveStep(ply, doc) then return nil, "forbidden" end
	LD_Docs.AppendHistory(doc, "reject", ply, note)
	doc.status = "rejected"
	doc.workflowStep = ""
	doc.updatedAt = os.time()
	if IsValid(ply) then doc.updatedBy = ply:Nick() end
	return doc
end

