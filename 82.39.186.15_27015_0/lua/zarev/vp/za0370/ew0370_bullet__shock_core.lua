-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_bullet__shock_core.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19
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
			r1 = (r3 + 0)
			r5 = (r3 >= 0)
			r2 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.15999999642372131))
			r6 = (r3 >= 1)
			r7 = (r6 and 1.0 or 0.0)
			r6 = fma(r2, (-1), 1)
			r8 = (r3 >= 0.15999999642372131)
			r9 = (r8 and 1.0 or 0.0)
			r8 = fma(r2, (-1), 1)
			r10 = fma(r1, 0.50000027939677871, 1)
			r11 = fma(r1, 0.50000027939677871, 1)
			r1 = (0.0 - r9)
			r12 = fma(r2, r1, r2)
			r2 = (r3 >= 0.4699999988079071)
			r1 = (r2 and 1.0 or 0.0)
			r2 = fma(0.77419357319652204, r5, 1.0800000429153442)
			r13 = (r3 + (-0.4699999988079071))
			r3 = fma(0.77419357319652204, r5, 1.0800000429153442)
			r5 = A.ScaleAttr[2]
			r14 = fma(r10, r12, r6)
			r6 = (0.0 - r1)
			r10 = fma(r9, r6, r9)
			r9 = fma(r11, r12, r8)
			r12 = (0.0 - r7)
			r8 = fma(r1, r12, r1)
			r12 = fma(r2, r10, r14)
			r2 = fma(r3, r10, r9)
			r3 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r14 = fma(1.1132073827212545, r13, 1.3200000524520874)
			r1 = fma(1.1132073827212545, r13, 1.3200000524520874)
			r13 = fma(r14, r8, r12)
			r14 = A.EmtMat0Attr[1]
			r12 = A.EmtMat0Attr[2]
			r11 = A.EmtMat0Attr[3]
			r6 = A.EmtMat0Attr[4]
			r15 = fma(r1, r8, r2)
			r1 = fma(r7, 1.9099999666213989, r13)
			r13 = A.EmtMat1Attr[1]
			r2 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r16 = A.EmtMat1Attr[4]
			r17 = fma(r7, 1.9099999666213989, r15)
			r7 = (r4 * r1)
			r4 = A.EmtMat2Attr[1]
			r1 = A.EmtMat2Attr[2]
			r15 = A.EmtMat2Attr[3]
			r18 = A.EmtMat2Attr[4]
			r19 = (r17 * r5)
			K[7] = (r7 * D[3][2])
			K[9] = (r19 * D[3][3])
			r19 = (r3 * r14)
			r14 = (r3 * r13)
			r13 = fma(r10, r12, r19)
			r19 = (r3 * r4)
			r3 = fma(r10, r2, r14)
			r2 = fma(r9, r11, r13)
			r13 = fma(r10, r1, r19)
			r10 = fma(r9, r8, r3)
			K[10] = (r2 + r6)
			r6 = fma(r9, r15, r13)
			K[8] = (r10 + r16)
			K[11] = (r6 + r18)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[7] * r5)
			r5 = (K[9] * r8)
			r8 = (r9 * W[12][1])
			r7 = (r9 * W[13][1])
			r6 = (r9 * W[14][1])
			r9 = fma(r5, W[12][2], r8)
			r8 = fma(r5, W[13][2], r7)
			r7 = fma(r5, W[14][2], r6)
			r6 = fma(0.0, W[12][3], r9)
			r9 = fma(0.0, W[13][3], r8)
			r8 = fma(0.0, W[14][3], r7)
			r7 = (r6 + W[12][4])
			r6 = (r9 + W[13][4])
			r9 = (r8 + W[14][4])
			r8 = (r7 + K[10])
			r7 = (r6 + K[8])
			r6 = (r8 * W[11][1])
			r5 = (r8 * W[10][1])
			r10 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = (r9 + K[11])
			r9 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[9][2], r10)
			r10 = fma(r7, W[8][2], r11)
			r11 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r6)
			r6 = fma(r8, W[9][3], r5)
			r5 = fma(r8, W[8][3], r10)
			r10 = (r11 + W[11][4])
			r11 = (r9 + W[10][4])
			r9 = (r6 + W[9][4])
			r6 = (r5 + W[8][4])
			r3 = r6
			r2 = r9
			r1 = r11
			r4 = r10
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

