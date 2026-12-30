-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_charge__trail_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r10 = (r6 > 0.0)
			r11 = sqrt(r9)
			r12 = (r7 > 0.0)
			r7 = (r11 > 0.0)
			r11 = r6
			if r10 then
				r6 = rsq(r2)
				r2 = r6
			else
				r2 = 0
			end
			r6 = r2
			if (not r10) then
				r6 = 0
			end
			K[27] = r6
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = mn(0.0, r4)
			r13 = r8
			if r7 then
				r14 = rsq(r9)
				r11 = r14
			end
			r14 = (r2 + (-0.0))
			r2 = clamp(r14, 0.0, 1.0)
			r14 = r11
			if r10 then
				r9 = (r6 * D[8][1])
				r15 = r9
			else
				r15 = 0
			end
			K[21] = r15
			if r10 then
				r15 = (r6 * D[9][1])
				K[7] = r15
			else
				K[7] = 0
			end
			if r12 then
				r15 = (r8 * D[8][2])
				r9 = r15
			else
				r9 = 0
			end
			K[23] = r9
			if r12 then
				r9 = (r8 * D[9][2])
				r15 = r9
			else
				r15 = 0
			end
			K[8] = r15
			if r10 then
				r15 = (r6 * D[10][1])
				K[27] = r15
			end
			r15 = (r2 + r5)
			if r12 then
				r2 = (r8 * D[10][2])
				r13 = r2
			end
			K[18] = r13
			if (not r10) then
				K[21] = 0
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			if (not r12) then
				K[23] = 0
			end
			if r7 then
				r12 = (r11 * D[8][3])
				r10 = r12
			else
				r10 = 0
			end
			K[20] = r10
			if r7 then
				r10 = (r11 * D[9][3])
				r12 = r10
			else
				r12 = 0
			end
			K[15] = r12
			if r7 then
				r12 = (r11 * D[10][3])
				r14 = r12
			end
			K[13] = r14
			if (not r7) then
				K[13] = 0
			end
			if (not r7) then
				K[15] = 0
			end
			if (not r7) then
				K[20] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.RandomAttr[2]
			r14 = (r4 * 2.0)
			r12 = A.RandomAttr[3]
			r11 = floor(r14)
			r14 = (r7 * 2.0)
			r10 = floor(r14)
			r14 = (r12 * 2.0)
			r13 = floor(r14)
			r14 = (r10 > 0.0)
			r2 = (r14 and 1.0 or 0.0)
			r14 = (r11 > 0.0)
			r8 = (r14 and 1.0 or 0.0)
			r14 = (r10 < 0.0)
			r10 = (r14 and 1.0 or 0.0)
			r14 = (r11 < 0.0)
			r11 = (r14 and 1.0 or 0.0)
			r14 = (r13 > 0.0)
			r5 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r10)
			r10 = (r2 + r14)
			r2 = (r13 < 0.0)
			r13 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r11)
			r11 = (r8 + r2)
			r8 = (0.0 - r13)
			r13 = (r5 + r8)
			r5 = (r10 * 0)
			r10 = (r4 + r7)
			r8 = (r4 + r12)
			r2 = (r11 * 0)
			r11 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r6 = A.InitRotateAttr[3]
			r9 = (r7 + r12)
			r16 = fma(r10, 0.5, (-0.5))
			r10 = fma(r8, 0.5, (-0.5))
			r8 = (r3 + 0)
			r17 = (r13 * 0)
			r13 = (r16 * 0)
			r16 = (r10 * 0)
			r10 = fma(r9, 0.5, (-0.5))
			r9 = fma(r8, (-0.17000001668930054), 1)
			r18 = fma(r8, (-0.17000001668930054), 1)
			r19 = fma(r13, 2.0, 0)
			r13 = fma(r16, 2.0, 0)
			r16 = (r10 * 0)
			r10 = fma(r8, (-0.17000001668930054), 1)
			r8 = (r19 * r5)
			r20 = (r13 * r2)
			r21 = (r5 * r11)
			r5 = (r2 * r6)
			r2 = (r17 * r14)
			r22 = fma(r16, 2.0, 0)
			r16 = A.ScaleAttr[2]
			r23 = fma(r8, (-2.0), r19)
			r19 = fma(r20, (-2.0), r13)
			r13 = fma(r21, (-2.0), r11)
			r11 = (r3 >= 0)
			r21 = (r11 and 1.0 or 0.0)
			r11 = fma(r5, (-2.0), r6)
			r5 = fma(r2, (-2.0), r14)
			r14 = (r12 + (-0.5))
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = (r4 + (-0.5))
			r4 = fma(r21, (-1), 1)
			r2 = fma(r14, 6.2831854820251465, r11)
			r14 = (0.0 - r3)
			r11 = fma(r21, r14, r21)
			r14 = (r22 * r17)
			r17 = (r7 + (-0.5))
			r7 = fma(r12, 6.2831854820251465, r13)
			r12 = fma(r21, (-1), 1)
			r13 = fma(r21, (-1), 1)
			r21 = fma(r18, r11, r4)
			r4 = fma(r14, (-2.0), r22)
			r22 = fma(r17, 6.2831854820251465, r5)
			r5 = fma(r19, r1, r2)
			r2 = fma(r23, r1, r7)
			r23 = A.ScaleAttr[3]
			r7 = fma(r9, r11, r12)
			r9 = fma(r10, r11, r13)
			r11 = fma(r3, 0.82999998331069946, r21)
			r21 = fma(r4, r1, r22)
			r4 = fma(r3, 0.82999998331069946, r7)
			r7 = sin(r5)
			r1 = cos(r5)
			r5 = (r11 * r16)
			r11 = sin(r2)
			r16 = cos(r2)
			r2 = fma(r3, 0.82999998331069946, r9)
			K[9] = sin(r21)
			r9 = (r15 * r4)
			r4 = cos(r21)
			K[11] = (r5 * D[3][3])
			K[29] = (r9 * D[3][2])
			r9 = (r1 * r11)
			r5 = (r7 * r16)
			r21 = (r2 * r23)
			r23 = (r1 * r16)
			r2 = (r7 * r11)
			r15 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r13 = (0.0 - r5)
			K[22] = fma(K[9], r9, r13)
			K[28] = (r21 * D[3][4])
			K[24] = (r1 * r4)
			K[25] = (r7 * r4)
			K[26] = fma(K[9], r2, r23)
			K[12] = fma(K[9], r23, r2)
			K[19] = (r11 * r4)
			r11 = (0.0 - r9)
			K[10] = fma(K[9], r5, r11)
			K[30] = (r16 * r4)
			r16 = (r15 * D[4][1])
			r4 = (r15 * D[6][1])
			r5 = (r15 * D[5][1])
			r15 = fma(r3, D[4][2], r16)
			r16 = fma(r3, D[6][2], r4)
			r4 = fma(r3, D[5][2], r5)
			r5 = fma(r22, D[4][3], r15)
			r15 = fma(r22, D[5][3], r4)
			K[16] = (r5 + D[4][4])
			r5 = fma(r22, D[6][3], r16)
			K[17] = (r15 + D[5][4])
			K[14] = (r5 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[11] * r8)
			r8 = (K[29] * r6)
			r6 = (r5 * K[22])
			r9 = (K[28] * r7)
			r7 = (r5 * K[26])
			r10 = fma(r8, K[24], r6)
			r6 = (r5 * K[19])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[25], r7)
			r7 = fma(K[12], r9, r10)
			r10 = (0.0 - r8)
			r12 = fma(K[9], r10, r6)
			r10 = fma(0.0, r8, r11)
			r11 = fma(K[10], r9, r5)
			r5 = (0.0 + r7)
			r7 = fma(K[30], r9, r12)
			r12 = fma(0.0, r9, r10)
			r10 = (0.0 + r11)
			r11 = (r5 * K[21])
			r9 = (0.0 + r7)
			r7 = (r5 * K[7])
			r8 = fma(r10, K[23], r11)
			r11 = (r5 * K[27])
			r5 = (r12 + 1.0)
			r12 = fma(r10, K[8], r7)
			r7 = fma(r9, K[20], r8)
			r8 = fma(r10, K[18], r11)
			r11 = fma(r9, K[15], r12)
			r12 = fma(K[16], r5, r7)
			r7 = fma(r9, K[13], r8)
			r8 = fma(K[17], r5, r11)
			r11 = (r12 * W[11][1])
			r9 = (r12 * W[9][1])
			r10 = (r12 * W[8][1])
			r6 = (r12 * W[10][1])
			r12 = fma(K[14], r5, r7)
			r5 = fma(r8, W[11][2], r11)
			r11 = fma(r8, W[9][2], r9)
			r9 = fma(r8, W[8][2], r10)
			r10 = fma(r8, W[10][2], r6)
			r8 = fma(r12, W[11][3], r5)
			r5 = fma(r12, W[9][3], r11)
			r11 = fma(r12, W[8][3], r9)
			r9 = fma(r12, W[10][3], r10)
			r10 = (r8 + W[11][4])
			r8 = (r5 + W[9][4])
			r5 = (r11 + W[8][4])
			r11 = (r9 + W[10][4])
			r4 = r5
			r3 = r8
			r1 = r11
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

