-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_impact__dist.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			if r10 then
				r6 = rsq(r4)
				r4 = r6
			else
				r4 = 0
			end
			r6 = r4
			if (not r10) then
				r6 = 0
			end
			K[24] = r6
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r7 = r5
			else
				r7 = 0
			end
			r5 = r7
			r7 = (r9 + (-0.0))
			r9 = clamp(r7, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[10] = r4
			if (not r8) then
				r5 = 0
			end
			K[9] = r5
			r7 = (r9 + r2)
			if r10 then
				r2 = (r6 * D[8][1])
				K[26] = r2
			else
				K[26] = 0
			end
			if r10 then
				r2 = (r6 * D[9][1])
				K[8] = r2
			else
				K[8] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[25] = r2
			else
				K[25] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[7] = r2
			else
				K[7] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[17] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[11] = r9
			else
				K[11] = 0
			end
			if r10 then
				r10 = (r6 * D[10][1])
				K[24] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[10] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r8) then
				K[17] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.ScaleAttr[4]
			r11 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r4 = A.LocalVecAttr[3]
			r10 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r2 = (r11 * r11)
			r12 = (r2 * 0)
			r2 = (r12 * 0.5)
			r13 = (r2 * (-1))
			r2 = (r12 * 0.5)
			r14 = (r2 * 0)
			r2 = (r12 * 0.5)
			r12 = (r2 * 0)
			r2 = fma(r11, r1, r12)
			r1 = fma(r11, r5, r13)
			r5 = fma(r11, r4, r14)
			r11 = (r3 >= 0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 1)
			r4 = (r11 and 1.0 or 0.0)
			r11 = fma(r2, r8, r10)
			r10 = (r3 + 0)
			r3 = A.ScaleAttr[2]
			r2 = fma(r1, r8, r6)
			r1 = fma(r14, (-2.0799999237060547), 2.0799999237060547)
			r6 = fma(r14, (-2.0799999237060547), 2.0799999237060547)
			r13 = fma(r14, (-2.0799999237060547), 2.0799999237060547)
			r12 = (0.0 - r14)
			r15 = fma(r4, r12, r14)
			r14 = (r11 * D[4][1])
			r12 = fma(r10, 7.9200000762939453, 2.0799999237060547)
			r16 = A.ScaleAttr[3]
			r17 = fma(r10, 7.9200000762939453, 2.0799999237060547)
			r18 = fma(r10, 7.9200000762939453, 2.0799999237060547)
			r10 = fma(r5, r8, r9)
			r8 = (r11 * D[5][1])
			r9 = fma(r2, D[4][2], r14)
			r14 = fma(r12, r15, r1)
			r12 = fma(r17, r15, r6)
			r6 = fma(r18, r15, r13)
			r13 = fma(r2, D[5][2], r8)
			r8 = fma(r10, D[4][3], r9)
			r9 = fma(r4, 10, r14)
			r14 = (r11 * D[6][1])
			r11 = fma(r4, 10, r12)
			r12 = fma(r4, 10, r6)
			r6 = fma(r10, D[5][3], r13)
			K[27] = (r8 + D[4][4])
			r8 = (r7 * r9)
			r9 = fma(r2, D[6][2], r14)
			r14 = (r11 * r3)
			K[19] = (r6 + D[5][4])
			r6 = (0.0 - W[17][1])
			r11 = (K[27] + r6)
			K[21] = (r8 * D[3][2])
			r8 = fma(r10, D[6][3], r9)
			K[13] = (r14 * D[3][3])
			r14 = (r12 * r16)
			r12 = (0.0 - W[17][2])
			r16 = (K[19] + r12)
			r12 = (r11 * r11)
			K[23] = (r8 + D[6][4])
			r8 = fma(r16, r16, r12)
			r12 = (0.0 - W[17][3])
			r16 = (K[23] + r12)
			K[12] = (r14 * D[3][4])
			r14 = fma(r16, r16, r8)
			r16 = sqrt(r14)
			r14 = mn(r16, 2)
			K[22] = (r14 * 0.5)
			K[18] = (0.0 - K[19])
			K[20] = (0.0 - K[27])
			K[14] = (0.0 - K[23])
			r14 = (K[27] * W[11][1])
			r16 = (K[27] * W[10][1])
			r8 = fma(K[19], W[11][2], r14)
			r14 = fma(K[19], W[10][2], r16)
			r16 = fma(K[23], W[11][3], r8)
			r8 = fma(K[23], W[10][3], r14)
			r14 = (r16 + W[11][4])
			r16 = (r8 + W[10][4])
			r8 = fma(0.0, r16, r14)
			r12 = (1.0 / r8)
			r8 = fma(0.0, r14, r16)
			r14 = (r8 * r12)
			r8 = (0.0 - W[18][2])
			r12 = fma(r14, W[18][4], r8)
			r8 = (1.0 / r12)
			r12 = (0.0 - W[18][3])
			r14 = fma(r8, r12, (-1))
			r12 = (r14 * 1)
			r14 = clamp(r12, 0.0, 1.0)
			K[15] = (r14 <= 0.0)
			if (not K[15]) then
			else
				K[16] = (W[18][2] * 5.0)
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[21] * r8)
			r8 = (K[13] * r5)
			r5 = (r6 * K[8])
			r9 = (r6 * K[26])
			r10 = (r6 * K[24])
			r6 = (K[12] * r7)
			r7 = fma(r8, K[7], r5)
			r5 = fma(r8, K[25], r9)
			r9 = fma(r8, K[10], r10)
			r10 = fma(r6, K[11], r7)
			r7 = fma(r6, K[17], r5)
			r5 = fma(r6, K[9], r9)
			r6 = (K[19] + r10)
			r10 = (K[27] + r7)
			r7 = (K[18] + r6)
			r6 = (K[20] + r10)
			r10 = (K[23] + r5)
			r5 = fma(K[22], r7, K[19])
			r7 = fma(K[22], r6, K[27])
			r6 = (K[14] + r10)
			r10 = fma(K[22], r6, K[23])
			r6 = (r7 * W[9][1])
			r9 = (r7 * W[10][1])
			r8 = (r7 * W[11][1])
			r11 = fma(r5, W[9][2], r6)
			r6 = (r7 * W[8][1])
			r7 = fma(r5, W[10][2], r9)
			r9 = fma(r5, W[11][2], r8)
			r8 = fma(r10, W[9][3], r11)
			r11 = fma(r5, W[8][2], r6)
			r6 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[11][3], r9)
			r9 = (r8 + W[9][4])
			r8 = fma(r10, W[8][3], r11)
			r10 = (r6 + W[10][4])
			r6 = (r8 + W[8][4])
			r8 = (r7 + W[11][4])
			r2 = r6
			r3 = r9
			r1 = r10
			r4 = r8
			if (not K[15]) then
			else
				r1 = K[16]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

