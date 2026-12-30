-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_charge__trail_01.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r6)
			r9 = (r7 > 0.0)
			r7 = sqrt(r8)
			r10 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			r12 = D[10][3]
			if r9 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r7 > 0.0)
			r7 = r2
			if r10 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r9) then
				r7 = 0
			end
			K[17] = r7
			r6 = (r11 + (-0.0))
			r11 = clamp(r6, 0.0, 1.0)
			if (not r10) then
				r2 = 0
			end
			K[20] = r2
			if r13 then
				r6 = rsq(r8)
				r12 = r6
			end
			r6 = r12
			if r9 then
				r12 = (r7 * D[8][1])
				K[22] = r12
			else
				K[22] = 0
			end
			if r9 then
				r12 = (r7 * D[9][1])
				K[11] = r12
			else
				K[11] = 0
			end
			if r10 then
				r12 = (r2 * D[8][2])
				r8 = r12
			else
				r8 = 0
			end
			K[8] = r8
			if r10 then
				r8 = (r2 * D[9][2])
				r12 = r8
			else
				r12 = 0
			end
			r8 = (r11 + r5)
			K[18] = r12
			if r9 then
				r9 = (r7 * D[10][1])
				K[17] = r9
			end
			if r10 then
				r9 = (r2 * D[10][2])
				K[20] = r9
			end
			if (not r10) then
				K[18] = 0
			end
			if (not r10) then
				K[8] = 0
			end
			if (not r13) then
				r6 = 0
			end
			K[14] = r6
			if r13 then
				r10 = (r6 * D[8][3])
				K[21] = r10
			else
				K[21] = 0
			end
			if r13 then
				r10 = (r6 * D[9][3])
				K[7] = r10
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r6 * D[10][3])
				K[14] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r10 = (r4 * 2.0)
			r9 = (r13 * 2.0)
			r2 = floor(r10)
			r10 = floor(r9)
			r9 = (r4 + r13)
			r7 = (r2 < 0.0)
			r12 = (r7 and 1.0 or 0.0)
			r7 = (r2 > 0.0)
			r2 = (r7 and 1.0 or 0.0)
			r7 = (r4 + r6)
			r11 = (r10 < 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r13 + r6)
			r14 = (r10 > 0.0)
			r10 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r12)
			r12 = (r14 + r2)
			r2 = (r6 * 2.0)
			r14 = floor(r2)
			r2 = (0.0 - r5)
			r5 = (r2 + r10)
			r10 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r16 = fma(r9, 0.5, (-0.5))
			r9 = fma(r7, 0.5, (-0.5))
			r7 = (r3 + 0)
			r17 = fma(r11, 0.5, (-0.5))
			r11 = (r6 + (-0.5))
			r6 = (r14 < 0.0)
			r18 = (r6 and 1.0 or 0.0)
			r6 = (r9 * 0)
			r9 = (r14 > 0.0)
			r14 = (r9 and 1.0 or 0.0)
			r9 = (r16 * 0)
			r16 = fma(r6, 2.0, 0)
			r6 = fma(r9, 2.0, 0)
			r9 = (0.0 - r18)
			r18 = (r9 + r14)
			r14 = fma(r7, (-0.17000001668930054), 1)
			r9 = fma(r7, (-0.17000001668930054), 1)
			r19 = fma(r7, (-0.17000001668930054), 1)
			r7 = (r17 * 0)
			r17 = (r6 * r12)
			r20 = (r18 * 0)
			r18 = (r16 * r10)
			r21 = (r12 * r5)
			r12 = (r10 * r15)
			r10 = fma(r7, 2.0, 0)
			r7 = fma(r17, (-2.0), r6)
			r6 = (r20 * r2)
			r17 = fma(r18, (-2.0), r16)
			r16 = fma(r21, (-2.0), r5)
			r5 = (r3 >= 0)
			r21 = (r5 and 1.0 or 0.0)
			r5 = fma(r6, (-2.0), r2)
			r2 = fma(r12, (-2.0), r15)
			r12 = A.ScaleAttr[2]
			r15 = (r4 + (-0.5))
			r4 = fma(r21, (-1), 1)
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = fma(r21, (-1), 1)
			r18 = fma(r21, (-1), 1)
			r22 = (r10 * r20)
			r20 = (r13 + (-0.5))
			r13 = fma(r15, 6.2831854820251465, r16)
			r15 = fma(r11, 6.2831854820251465, r2)
			r11 = (0.0 - r3)
			r2 = fma(r21, r11, r21)
			r21 = fma(r22, (-2.0), r10)
			r22 = fma(r20, 6.2831854820251465, r5)
			r5 = fma(r7, r1, r13)
			r13 = fma(r17, r1, r15)
			r17 = A.ScaleAttr[3]
			r15 = fma(r9, r2, r6)
			r6 = fma(r14, r2, r4)
			r14 = fma(r19, r2, r18)
			r19 = fma(r21, r1, r22)
			r22 = fma(r3, 0.82999998331069946, r15)
			r15 = sin(r5)
			r21 = cos(r5)
			r5 = fma(r3, 0.82999998331069946, r6)
			r6 = cos(r13)
			r1 = sin(r13)
			r13 = fma(r3, 0.82999998331069946, r14)
			r14 = cos(r19)
			r3 = (r22 * r12)
			K[9] = sin(r19)
			r19 = (r8 * r5)
			K[12] = (r3 * D[3][3])
			K[13] = (r19 * D[3][2])
			r19 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r8 = (r15 * r6)
			r12 = (r1 * r21)
			r22 = (r13 * r17)
			r13 = (r15 * r1)
			r17 = (r21 * r6)
			r2 = (0.0 - r12)
			K[29] = fma(K[9], r8, r2)
			K[23] = (r22 * D[3][4])
			K[24] = (r6 * r14)
			K[25] = (r15 * r14)
			K[26] = fma(K[9], r13, r17)
			K[28] = fma(K[9], r17, r13)
			K[27] = (r1 * r14)
			r1 = (0.0 - r8)
			K[10] = fma(K[9], r12, r1)
			K[30] = (r21 * r14)
			r21 = (r19 * D[4][1])
			r14 = fma(r3, D[4][2], r21)
			r21 = (r19 * D[6][1])
			r1 = (r19 * D[5][1])
			r19 = fma(r3, D[6][2], r21)
			r21 = fma(r5, D[4][3], r14)
			r14 = fma(r3, D[5][2], r1)
			r3 = fma(r5, D[6][3], r19)
			K[19] = (r21 + D[4][4])
			r21 = fma(r5, D[5][3], r14)
			K[16] = (r3 + D[6][4])
			K[15] = (r21 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[12] * r8)
			r8 = (K[13] * r6)
			r6 = (r5 * K[29])
			r9 = (K[23] * r7)
			r7 = (r5 * K[26])
			r10 = (r5 * K[25])
			r11 = fma(r8, K[24], r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[27], r7)
			r7 = (0.0 - r8)
			r12 = fma(K[9], r7, r10)
			r7 = fma(K[28], r9, r11)
			r11 = fma(0.0, r8, r6)
			r8 = fma(K[10], r9, r5)
			r5 = fma(K[30], r9, r12)
			r12 = (0.0 + r7)
			r7 = fma(0.0, r9, r11)
			r11 = (0.0 + r8)
			r8 = (r12 * K[22])
			r9 = fma(r11, K[8], r8)
			r8 = (r12 * K[11])
			r6 = (0.0 + r5)
			r5 = (r12 * K[17])
			r12 = fma(r11, K[18], r8)
			r8 = fma(r6, K[21], r9)
			r9 = (r7 + 1.0)
			r7 = fma(r11, K[20], r5)
			r5 = fma(r6, K[7], r12)
			r12 = fma(K[19], r9, r8)
			r8 = fma(r6, K[14], r7)
			r7 = (r12 * W[11][1])
			r6 = (r12 * W[10][1])
			r11 = (r12 * W[9][1])
			r10 = fma(K[15], r9, r5)
			r5 = (r12 * W[8][1])
			r12 = fma(K[16], r9, r8)
			r8 = fma(r10, W[11][2], r7)
			r7 = fma(r10, W[10][2], r6)
			r6 = fma(r10, W[9][2], r11)
			r11 = fma(r10, W[8][2], r5)
			r10 = fma(r12, W[11][3], r8)
			r8 = fma(r12, W[10][3], r7)
			r7 = fma(r12, W[9][3], r6)
			r6 = fma(r12, W[8][3], r11)
			r12 = (r10 + W[11][4])
			r10 = (r8 + W[10][4])
			r8 = (r7 + W[9][4])
			r7 = (r6 + W[8][4])
			r3 = r7
			r2 = r8
			r1 = r10
			r4 = r12
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

