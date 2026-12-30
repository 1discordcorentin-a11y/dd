-- oink.industries
-- lua source: lua/zarev/vp/za0061/ew0061_charge__trail.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r6 = A.RandomAttr[1]
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r10 = (r7 > 0.0)
			r7 = sqrt(r9)
			r11 = (r5 > 0.0)
			r5 = mn(0.0, r6)
			r12 = D[10][3]
			if r10 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r7 > 0.0)
			r7 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r7 = 0
			end
			K[18] = r7
			r8 = (r5 + (-0.0))
			r5 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r2 = 0
			end
			K[11] = r2
			if r13 then
				r8 = rsq(r9)
				r12 = r8
			end
			r8 = r12
			if r10 then
				r12 = (r7 * D[8][1])
				K[22] = r12
			else
				K[22] = 0
			end
			if r10 then
				r12 = (r7 * D[9][1])
				K[13] = r12
			else
				K[13] = 0
			end
			if r11 then
				r12 = (r2 * D[8][2])
				r9 = r12
			else
				r9 = 0
			end
			K[9] = r9
			if r11 then
				r9 = (r2 * D[9][2])
				r12 = r9
			else
				r12 = 0
			end
			r9 = (r5 + r4)
			K[19] = r12
			if r10 then
				r10 = (r7 * D[10][1])
				K[18] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[11] = r10
			end
			if (not r11) then
				K[19] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r13) then
				r8 = 0
			end
			K[15] = r8
			if r13 then
				r11 = (r8 * D[8][3])
				K[23] = r11
			else
				K[23] = 0
			end
			if r13 then
				r11 = (r8 * D[9][3])
				K[7] = r11
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r8 * D[10][3])
				K[15] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[3]
			r8 = A.RandomAttr[2]
			r11 = (r6 * 2.0)
			r10 = floor(r11)
			r11 = (r6 + r13)
			r2 = (r8 * 2.0)
			r7 = floor(r2)
			r2 = (r13 * 2.0)
			r12 = floor(r2)
			r2 = (r6 + r8)
			r4 = (r8 + r13)
			r5 = (r10 > 0.0)
			r14 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r15 = (r10 < 0.0)
			r10 = (r15 and 1.0 or 0.0)
			r15 = fma(r2, 0.5, (-0.5))
			r2 = fma(r4, 0.5, (-0.5))
			r4 = fma(r11, 0.5, (-0.5))
			r11 = (r12 > 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (r12 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r7 > 0.0)
			r17 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r10)
			r10 = (r14 + r11)
			r11 = (r7 < 0.0)
			r7 = (r11 and 1.0 or 0.0)
			r11 = fma(0.19999998807907104, r5, 0.80000001192092896)
			r14 = fma(0.19999998807907104, r5, 0.80000001192092896)
			r18 = fma(0.19999998807907104, r5, 0.80000001192092896)
			r5 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r21 = (r3 >= 0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r7)
			r7 = (r17 + r21)
			r21 = (0.0 - r12)
			r12 = (r16 + r21)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = (r2 * 0)
			r2 = fma(r22, (-0.80000001192092896), 0.80000001192092896)
			r21 = fma(r22, (-0.80000001192092896), 0.80000001192092896)
			r17 = fma(r22, (-0.80000001192092896), 0.80000001192092896)
			r23 = (0.0 - r3)
			r24 = fma(r22, r23, r22)
			r22 = (r7 * 0)
			r7 = fma(r16, 2.0, 0)
			r16 = (r10 * 0)
			r10 = (r15 * 0)
			r15 = (r4 * 0.01745329238474369)
			r4 = fma(r18, r24, r17)
			r18 = (r22 * r5)
			r17 = (r16 * r20)
			r23 = fma(r10, 2.0, 0)
			r10 = fma(r15, 2.0, 0.034906584769487381)
			r15 = (r12 * 0)
			r12 = fma(r14, r24, r21)
			r21 = fma(r18, (-2.0), r5)
			r18 = A.ScaleAttr[2]
			r5 = fma(r17, (-2.0), r20)
			r20 = A.ScaleAttr[3]
			r17 = fma(r11, r24, r2)
			r2 = (r6 + (-0.5))
			r6 = (r23 * r22)
			r22 = (r10 * r16)
			r16 = (r15 * r19)
			r24 = (r13 + (-0.5))
			r13 = fma(r2, 0, r21)
			r21 = fma(r6, (-2.0), r23)
			r6 = fma(r22, (-2.0), r10)
			r22 = fma(r16, (-2.0), r19)
			r16 = fma(r24, 6.2831854820251465, r5)
			r24 = (r7 * r15)
			r15 = (r8 + (-0.5))
			r8 = fma(r3, 1, r17)
			r17 = fma(r3, 1, r12)
			r12 = fma(r3, 1, r4)
			r4 = fma(r6, r1, r16)
			r16 = fma(r24, (-2.0), r7)
			r24 = fma(r15, 0, r22)
			r15 = fma(r21, r1, r13)
			r21 = (r17 * r18)
			r18 = (r9 * r8)
			r9 = fma(r16, r1, r24)
			r24 = A.ScaleAttr[4]
			r16 = sin(r4)
			r8 = (r12 * r20)
			r12 = cos(r4)
			r4 = sin(r15)
			r20 = (r1 + D[2][4])
			r1 = cos(r15)
			K[29] = (r18 * D[3][2])
			r18 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			K[8] = (r21 * D[3][3])
			r21 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			K[25] = sin(r9)
			r7 = cos(r9)
			r9 = (r20 * r20)
			r6 = (r4 * r12)
			r3 = (r16 * r1)
			r5 = (r16 * r4)
			K[27] = (r8 * D[3][4])
			r8 = (r9 * 0)
			r9 = (r12 * r1)
			r19 = (0.0 - r3)
			K[30] = fma(K[25], r6, r19)
			K[17] = (r12 * r7)
			r12 = (r8 * 0.5)
			r19 = (r12 * 0)
			r12 = (r8 * 0.5)
			r10 = (r12 * (-1))
			K[26] = fma(K[25], r5, r9)
			r12 = (r8 * 0.5)
			r8 = (r12 * 0)
			K[28] = fma(K[25], r9, r5)
			K[24] = (r16 * r7)
			r16 = fma(r20, r18, r19)
			K[12] = (r4 * r7)
			r4 = fma(r20, r15, r10)
			r10 = (0.0 - r6)
			K[10] = fma(K[25], r3, r10)
			r3 = fma(r16, r24, r21)
			r16 = fma(r20, r17, r8)
			r20 = fma(r4, r24, r13)
			K[16] = (r1 * r7)
			r1 = (r3 * D[4][1])
			r7 = (r3 * D[6][1])
			r13 = fma(r16, r24, r22)
			r22 = (r3 * D[5][1])
			r3 = fma(r20, D[4][2], r1)
			r1 = fma(r20, D[6][2], r7)
			r7 = fma(r20, D[5][2], r22)
			r20 = fma(r13, D[4][3], r3)
			r3 = fma(r13, D[5][3], r7)
			K[21] = (r20 + D[4][4])
			r20 = fma(r13, D[6][3], r1)
			K[20] = (r3 + D[5][4])
			K[14] = (r20 + D[6][4])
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
			r8 = fma(0.5, (-0.10000000149011612), r5)
			r5 = fma(0.5, (-0.10000000149011612), r6)
			r6 = (K[29] * r8)
			r8 = (K[8] * r5)
			r5 = (r8 * K[30])
			r9 = (K[27] * r7)
			r7 = (r8 * K[26])
			r10 = fma(r6, K[17], r5)
			r5 = fma(r6, K[24], r7)
			r7 = fma(K[28], r9, r10)
			r10 = (r8 * K[12])
			r11 = (0.0 * r8)
			r8 = fma(K[10], r9, r5)
			r5 = (0.0 + r7)
			r7 = (0.0 - r6)
			r12 = fma(K[25], r7, r10)
			r7 = fma(0.0, r6, r11)
			r6 = (0.0 + r8)
			r8 = (r5 * K[22])
			r11 = fma(K[16], r9, r12)
			r12 = fma(0.0, r9, r7)
			r7 = fma(r6, K[9], r8)
			r8 = (r5 * K[13])
			r9 = (0.0 + r11)
			r11 = (r5 * K[18])
			r5 = (r12 + 1.0)
			r12 = fma(r6, K[19], r8)
			r8 = fma(r9, K[23], r7)
			r7 = fma(r6, K[11], r11)
			r11 = fma(r9, K[7], r12)
			r12 = fma(K[21], r5, r8)
			r8 = fma(r9, K[15], r7)
			r9 = fma(K[20], r5, r11)
			r11 = (r12 * W[0][1])
			r7 = (r12 * W[1][1])
			r6 = fma(K[14], r5, r8)
			r5 = (r12 * W[2][1])
			r8 = (r12 * W[9][1])
			r10 = fma(r9, W[0][2], r11)
			r11 = fma(r9, W[1][2], r7)
			r7 = (r12 * W[3][1])
			r13 = fma(r9, W[2][2], r5)
			r5 = fma(r9, W[9][2], r8)
			r8 = fma(r6, W[0][3], r10)
			r10 = fma(r6, W[1][3], r11)
			r11 = fma(r9, W[3][2], r7)
			r7 = fma(r6, W[2][3], r13)
			r13 = fma(r6, W[9][3], r5)
			r5 = (r8 + W[0][4])
			r8 = (r10 + W[1][4])
			r10 = fma(r6, W[3][3], r11)
			r11 = (r7 + W[2][4])
			r7 = (r5 * W[7][1])
			r14 = (r5 * W[6][1])
			r5 = (r10 + W[3][4])
			r10 = (r11 + 0.05000000074505806)
			r11 = fma(r8, W[7][2], r7)
			r7 = fma(r8, W[6][2], r14)
			r14 = (r12 * W[11][1])
			r8 = (r12 * W[8][1])
			r12 = fma(r10, W[7][3], r11)
			r11 = fma(r10, W[6][3], r7)
			r7 = fma(r9, W[11][2], r14)
			r14 = fma(r9, W[8][2], r8)
			r9 = fma(r5, W[7][4], r12)
			r12 = fma(r5, W[6][4], r11)
			r5 = (1.0 / r9)
			r9 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[8][3], r14)
			r14 = (r9 + W[11][4])
			r9 = (r7 + W[8][4])
			r7 = (r12 * r5)
			r12 = (r13 + W[9][4])
			r13 = (r7 * r14)
			r2 = r9
			r3 = r12
			r1 = r13
			r4 = r14
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

