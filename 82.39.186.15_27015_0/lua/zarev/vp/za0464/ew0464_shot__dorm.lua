-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_shot__dorm.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = (r1 + D[2][4])
			r1 = A.ScaleAttr[4]
			r4 = A.ScaleAttr[1]
			r5 = A.ScaleAttr[2]
			r6 = A.ScaleAttr[3]
			r7 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r10 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r13 = (r3 * r3)
			r14 = (r13 * 0)
			r13 = (r14 * 0.5)
			r15 = (r13 * 0)
			r13 = (r14 * 0.5)
			r16 = (r13 * (-1))
			r13 = (r14 * 0.5)
			r14 = (r13 * 0)
			r13 = fma(r3, r7, r15)
			r15 = fma(r3, r8, r16)
			r16 = fma(r3, r9, r14)
			r14 = mn(0.0, r2)
			r2 = (r5 * 1.2000000476837158)
			r5 = (r6 * 1.2000000476837158)
			r6 = fma(r13, r1, r10)
			r10 = fma(r15, r1, r11)
			r15 = fma(r16, r1, r12)
			r12 = (r14 + (-0.0))
			r14 = clamp(r12, 0.0, 1.0)
			K[12] = (r2 * D[3][3])
			r2 = (r6 * D[4][1])
			r12 = (r6 * D[5][1])
			r1 = (r14 + r4)
			r14 = fma(r10, D[4][2], r2)
			r2 = (r6 * D[6][1])
			r6 = fma(r10, D[5][2], r12)
			r12 = (r1 * 1.2000000476837158)
			r1 = fma(r15, D[4][3], r14)
			r14 = fma(r10, D[6][2], r2)
			r10 = fma(r15, D[5][3], r6)
			K[14] = (r12 * D[3][2])
			K[9] = (r1 + D[4][4])
			r1 = fma(r15, D[6][3], r14)
			K[11] = (r10 + D[5][4])
			K[13] = (r5 * D[3][4])
			r5 = (K[9] * W[11][1])
			r10 = (K[9] * W[10][1])
			K[8] = (r1 + D[6][4])
			r1 = fma(K[11], W[11][2], r5)
			r5 = fma(K[11], W[10][2], r10)
			r10 = fma(K[8], W[11][3], r1)
			r1 = fma(K[8], W[10][3], r5)
			r5 = (r10 + W[11][4])
			r10 = (r1 + W[10][4])
			r1 = fma(0.0, r10, r5)
			r14 = (1.0 / r1)
			r1 = fma(0.0, r5, r10)
			r5 = (r1 * r14)
			r1 = (0.0 - W[18][2])
			r14 = fma(r5, W[18][4], r1)
			r5 = (1.0 / r14)
			r14 = (0.0 - W[18][3])
			r1 = fma(r5, r14, (-0.10000000149011612))
			r5 = (r1 * 0.7142857150459776)
			r1 = clamp(r5, 0.0, 1.0)
			K[10] = (r1 <= 0.0)
			if (not K[10]) then
			else
				K[7] = (W[18][2] * 5.0)
			end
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[12] * r8)
			r8 = (K[14] * r6)
			r6 = (K[13] * r7)
			r7 = (r8 * W[12][1])
			r9 = (r8 * W[13][1])
			r10 = fma(r5, W[12][2], r7)
			r7 = (r8 * W[14][1])
			r8 = fma(r5, W[13][2], r9)
			r9 = fma(r5, W[14][2], r7)
			r5 = fma(r6, W[12][3], r10)
			r10 = fma(r6, W[13][3], r8)
			r8 = fma(r6, W[14][3], r9)
			r6 = (r5 + W[12][4])
			r5 = (r10 + W[13][4])
			r10 = (r8 + W[14][4])
			r8 = (r10 + K[8])
			r10 = (r6 + K[9])
			r6 = (r5 + K[11])
			r5 = (r10 * W[9][1])
			r9 = (r10 * W[8][1])
			r7 = (r10 * W[11][1])
			r11 = (r10 * W[10][1])
			r10 = fma(r6, W[9][2], r5)
			r5 = fma(r6, W[8][2], r9)
			r9 = fma(r6, W[11][2], r7)
			r7 = fma(r6, W[10][2], r11)
			r6 = fma(r8, W[9][3], r10)
			r10 = fma(r8, W[8][3], r5)
			r5 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r7)
			r8 = (r6 + W[9][4])
			r6 = (r10 + W[8][4])
			r10 = (r5 + W[11][4])
			r5 = (r9 + W[10][4])
			r2 = r6
			r4 = r8
			r1 = r5
			r3 = r10
			if (not K[10]) then
			else
				r1 = K[7]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

