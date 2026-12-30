-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_hit__grain_s.lua
local H = ...
local band = H.band
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r1 = (r3 >= 0)
			r5 = (r1 and 1.0 or 0.0)
			r1 = (r3 >= 0.20000000298023224)
			r2 = (r1 and 1.0 or 0.0)
			r1 = (r3 + 0)
			r6 = fma(r5, 0, 0)
			r7 = fma(r5, 0, 0)
			r8 = (0.0 - r2)
			r9 = fma(r5, r8, r5)
			r5 = fma(4.9999999254941949, r1, 0)
			r8 = (r3 + (-0.20000000298023224))
			r10 = (r3 >= 0.49000000953674316)
			r11 = (r10 and 1.0 or 0.0)
			r10 = fma(4.9999999254941949, r1, 0)
			r1 = (r3 + (-0.49000000953674316))
			r12 = fma(r5, r9, r6)
			r5 = fma((-0.41379311053562945), r8, 1)
			r6 = (0.0 - r11)
			r13 = fma(r2, r6, r2)
			r6 = (r3 >= 0.72000002861022949)
			r2 = (r6 and 1.0 or 0.0)
			r6 = fma((-0.41379311053562945), r8, 1)
			r8 = fma(r10, r9, r7)
			r7 = (r3 + (-0.72000002861022949))
			r9 = (r3 >= 0.89999997615814209)
			r10 = (r9 and 1.0 or 0.0)
			r9 = fma(r5, r13, r12)
			r5 = (0.0 - r2)
			r12 = fma(r11, r5, r11)
			r11 = fma((-1), r1, 0.87999999523162842)
			r5 = fma(r6, r13, r8)
			r8 = fma((-1.8333337748493492), r7, 0.64999997615814209)
			r13 = fma((-1.8333337748493492), r7, 0.64999997615814209)
			r7 = (r3 + (-0.89999997615814209))
			r6 = fma((-1), r1, 0.87999999523162842)
			r1 = fma(r11, r12, r9)
			r9 = (0.0 - r10)
			r11 = fma(r2, r9, r2)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = fma((-3.1999991655351723), r7, 0.31999999284744263)
			r9 = fma((-3.1999991655351723), r7, 0.31999999284744263)
			r7 = fma(r6, r12, r5)
			r5 = A.ScaleAttr[2]
			r12 = fma(r8, r11, r1)
			r8 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r14 = (0.0 - r3)
			r15 = fma(r10, r14, r10)
			r10 = fma(r13, r11, r7)
			r11 = A.EmtMat2Attr[1]
			r7 = A.EmtMat2Attr[2]
			r13 = A.EmtMat2Attr[3]
			r14 = A.EmtMat2Attr[4]
			r16 = fma(r9, r15, r12)
			r9 = fma(r2, r15, r10)
			r10 = A.EmtMat0Attr[1]
			r15 = A.EmtMat0Attr[2]
			r2 = A.EmtMat0Attr[3]
			r12 = A.EmtMat0Attr[4]
			r17 = fma(r3, 0, r16)
			r16 = A.EmtMat1Attr[1]
			r18 = A.EmtMat1Attr[2]
			r19 = A.EmtMat1Attr[3]
			r20 = A.EmtMat1Attr[4]
			r21 = fma(r3, 0, r9)
			r3 = (r4 * r17)
			r17 = (r21 * r5)
			K[11] = (r3 * D[3][2])
			r3 = (r8 * r11)
			K[9] = (r17 * D[3][3])
			r17 = (r8 * r10)
			r10 = fma(r1, r7, r3)
			r7 = (r8 * r16)
			r8 = fma(r1, r15, r17)
			r17 = fma(r6, r13, r10)
			r13 = fma(r1, r18, r7)
			r18 = fma(r6, r2, r8)
			K[7] = (r17 + r14)
			r14 = fma(r6, r19, r13)
			K[8] = (r18 + r12)
			K[10] = (r14 + r20)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r8 = (r6 ~= 0)
			r6 = r5
			if r7 then
				r6 = 0.5
			end
			r5 = r6
			if r8 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r5 = (-0.5)
			end
			if (not r8) then
				r9 = (-0.5)
			end
			r8 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r5)
			r5 = (K[11] * r9)
			r9 = (K[9] * r8)
			r8 = (r5 * W[13][1])
			r7 = (r5 * W[12][1])
			r6 = (r5 * W[14][1])
			r5 = fma(r9, W[13][2], r8)
			r8 = fma(r9, W[12][2], r7)
			r7 = fma(r9, W[14][2], r6)
			r9 = fma(0.0, W[13][3], r5)
			r5 = fma(0.0, W[12][3], r8)
			r8 = fma(0.0, W[14][3], r7)
			r7 = (r9 + W[13][4])
			r9 = (r5 + W[12][4])
			r5 = (r8 + W[14][4])
			r8 = (r7 + K[10])
			r7 = (r9 + K[8])
			r9 = (r5 + K[7])
			r5 = (r7 * W[0][1])
			r6 = (r7 * W[1][1])
			r10 = (r7 * W[2][1])
			r11 = (r7 * W[8][1])
			r12 = fma(r8, W[0][2], r5)
			r5 = fma(r8, W[1][2], r6)
			r6 = fma(r8, W[2][2], r10)
			r10 = fma(r9, W[0][3], r12)
			r12 = fma(r9, W[1][3], r5)
			r5 = (r7 * W[3][1])
			r13 = fma(r9, W[2][3], r6)
			r6 = (r10 + W[0][4])
			r10 = (r12 + W[1][4])
			r12 = fma(r8, W[3][2], r5)
			r5 = (r13 + W[2][4])
			r13 = (r6 * W[7][1])
			r14 = fma(r9, W[3][3], r12)
			r12 = (r5 + 0.10000000149011612)
			r5 = (r6 * W[6][1])
			r6 = fma(r10, W[7][2], r13)
			r13 = (r14 + W[3][4])
			r14 = fma(r10, W[6][2], r5)
			r10 = (r7 * W[9][1])
			r5 = fma(r12, W[7][3], r6)
			r6 = (r7 * W[11][1])
			r7 = fma(r12, W[6][3], r14)
			r14 = fma(r13, W[7][4], r5)
			r5 = (1.0 / r14)
			r14 = fma(r8, W[11][2], r6)
			r6 = fma(r13, W[6][4], r7)
			r13 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[8][2], r11)
			r8 = fma(r9, W[11][3], r14)
			r14 = fma(r9, W[9][3], r13)
			r13 = fma(r9, W[8][3], r10)
			r9 = (r6 * r5)
			r6 = (r8 + W[11][4])
			r8 = (r14 + W[9][4])
			r14 = (r13 + W[8][4])
			r13 = (r9 * r6)
			r2 = r14
			r4 = r8
			r1 = r13
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

