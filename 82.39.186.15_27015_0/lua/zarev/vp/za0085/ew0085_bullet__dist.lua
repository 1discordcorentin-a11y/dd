-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_bullet__dist.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = A.RandomAttr[1]
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r2)
			r9 = sqrt(r6)
			r10 = sqrt(r8)
			r11 = (r5 > 0.0)
			r5 = (r9 > 0.0)
			r9 = (r10 > 0.0)
			r10 = mn(0.0, r7)
			if r11 then
				r7 = rsq(r2)
				r2 = r7
			else
				r2 = 0
			end
			r7 = r2
			if (not r11) then
				r7 = 0
			end
			K[18] = r7
			if r5 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r9 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = r8
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r5) then
				r2 = 0
			end
			K[16] = r2
			if (not r9) then
				r6 = 0
			end
			K[9] = r6
			r8 = (r10 + r4)
			if r11 then
				r4 = (r7 * D[8][1])
				K[20] = r4
			else
				K[20] = 0
			end
			if r11 then
				r4 = (r7 * D[9][1])
				K[8] = r4
			else
				K[8] = 0
			end
			if r5 then
				r4 = (r2 * D[8][2])
				K[14] = r4
			else
				K[14] = 0
			end
			if r5 then
				r4 = (r2 * D[9][2])
				K[21] = r4
			else
				K[21] = 0
			end
			if r9 then
				r4 = (r6 * D[8][3])
				r10 = r4
			else
				r10 = 0
			end
			K[11] = r10
			if r9 then
				r10 = (r6 * D[9][3])
				K[17] = r10
			else
				K[17] = 0
			end
			if r11 then
				r11 = (r7 * D[10][1])
				K[18] = r11
			end
			if r5 then
				r5 = (r2 * D[10][2])
				K[16] = r5
			end
			if r9 then
				r5 = (r6 * D[10][3])
				K[9] = r5
			end
			if (not r9) then
				K[11] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.ScaleAttr[2]
			r5 = A.ScaleAttr[3]
			r6 = (r3 >= 0)
			r2 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0.60000002384185791)
			r11 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r3 = A.ScaleAttr[4]
			r7 = (0.0 - r2)
			r10 = fma(r11, r7, r2)
			r7 = fma(r2, (-9.7399997711181641), 9.7399997711181641)
			r4 = fma(r2, (-9.7399997711181641), 9.7399997711181641)
			r12 = fma(r6, 7.2833328531848256, 9.7399997711181641)
			r13 = fma(r6, 7.2833328531848256, 9.7399997711181641)
			r14 = fma(r2, (-9.7399997711181641), 9.7399997711181641)
			r2 = fma(r6, 7.2833328531848256, 9.7399997711181641)
			r6 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r17 = fma(r12, r10, r7)
			r12 = fma(r13, r10, r4)
			r4 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r18 = (r1 + D[2][4])
			r1 = fma(r2, r10, r14)
			r14 = fma(r11, 14.109999656677246, r17)
			r17 = fma(r11, 14.109999656677246, r12)
			r12 = (r18 * r18)
			r2 = fma(r11, 14.109999656677246, r1)
			r11 = (r8 * r14)
			r8 = (r17 * r9)
			r17 = (r12 * 0)
			r12 = (r17 * 0.5)
			r9 = (r12 * (-1))
			r12 = (r17 * 0.5)
			r14 = (r12 * 0)
			r12 = (r17 * 0.5)
			r17 = (r12 * 0)
			r12 = fma(r18, r6, r17)
			K[7] = (r11 * D[3][2])
			r11 = fma(r18, r15, r9)
			r15 = (r2 * r5)
			r5 = fma(r18, r16, r14)
			K[19] = (r8 * D[3][3])
			r8 = fma(r12, r3, r4)
			r4 = fma(r11, r3, r13)
			r13 = (r8 * D[4][1])
			K[13] = (r15 * D[3][4])
			r15 = fma(r5, r3, r7)
			r7 = (r8 * D[5][1])
			r5 = fma(r4, D[4][2], r13)
			r13 = (r8 * D[6][1])
			r8 = fma(r4, D[5][2], r7)
			r7 = fma(r15, D[4][3], r5)
			r5 = fma(r4, D[6][2], r13)
			r13 = fma(r15, D[5][3], r8)
			K[15] = (r7 + D[4][4])
			r7 = fma(r15, D[6][3], r5)
			K[12] = (r13 + D[5][4])
			K[10] = (r7 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[7] * r8)
			r8 = (K[19] * r5)
			r5 = (r6 * K[20])
			r9 = (r6 * K[8])
			r10 = (K[13] * r7)
			r7 = fma(r8, K[14], r5)
			r5 = (r6 * K[18])
			r6 = fma(r8, K[21], r9)
			r9 = fma(r10, K[11], r7)
			r7 = fma(r10, K[17], r6)
			r6 = fma(r8, K[16], r5)
			r5 = (K[15] + r9)
			r9 = fma(r10, K[9], r6)
			r6 = (K[12] + r7)
			r7 = (K[10] + r9)
			r9 = (r5 * W[9][1])
			r10 = fma(r6, W[9][2], r9)
			r9 = (r5 * W[8][1])
			r8 = (r5 * W[10][1])
			r11 = fma(r7, W[9][3], r10)
			r10 = fma(r6, W[8][2], r9)
			r9 = (r5 * W[11][1])
			r5 = fma(r6, W[10][2], r8)
			r8 = (r11 + W[9][4])
			r11 = fma(r7, W[8][3], r10)
			r10 = fma(r6, W[11][2], r9)
			r9 = fma(r7, W[10][3], r5)
			r5 = (r11 + W[8][4])
			r11 = fma(r7, W[11][3], r10)
			r10 = (r9 + W[10][4])
			r9 = (r11 + W[11][4])
			r4 = r5
			r3 = r8
			r1 = r10
			r2 = r9
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

