-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_bullet__sentan.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r5 = sqrt(r9)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r7 > 0.0)
			r12 = (r5 > 0.0)
			r5 = r7
			if r10 then
				r7 = rsq(r2)
				r2 = r7
			else
				r2 = 0
			end
			r7 = mn(0.0, r4)
			r13 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r13 = 0
			end
			K[17] = r13
			if r12 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = (r7 + (-0.0))
			r7 = clamp(r14, 0.0, 1.0)
			r14 = r9
			if r10 then
				r15 = (r13 * D[8][1])
				r5 = r15
			end
			K[29] = r5
			if r10 then
				r5 = (r13 * D[9][1])
				K[24] = r5
			else
				K[24] = 0
			end
			if r11 then
				r5 = (r8 * D[8][2])
				r15 = r5
			else
				r15 = 0
			end
			K[23] = r15
			if r11 then
				r15 = (r8 * D[9][2])
				r5 = r15
			else
				r5 = 0
			end
			K[8] = r5
			if r10 then
				r5 = (r13 * D[10][1])
				K[17] = r5
			end
			r5 = (r7 + r6)
			if r11 then
				r6 = (r8 * D[10][2])
				r2 = r6
			end
			K[26] = r2
			if (not r10) then
				K[29] = 0
			end
			if (not r11) then
				K[26] = 0
			end
			if (not r11) then
				K[8] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if r12 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[20] = r10
			if r12 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[11] = r11
			if r12 then
				r11 = (r9 * D[10][3])
				r14 = r11
			end
			K[22] = r14
			if (not r12) then
				K[22] = 0
			end
			if (not r12) then
				K[11] = 0
			end
			if (not r12) then
				K[20] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r3 + 0)
			r10 = (r9 < 0.0)
			r2 = (r10 and 1.0 or 0.0)
			r10 = fma(r11, 2.3333341404795829, 0.52999997138977051)
			r6 = (r9 > 0.0)
			r9 = (r6 and 1.0 or 0.0)
			r6 = fma(r11, 0, 1)
			r8 = fma(r11, 2.3333341404795829, 0.52999997138977051)
			r11 = (r12 * 2.0)
			r7 = floor(r11)
			r11 = (0.0 - r2)
			r2 = (r11 + r9)
			r11 = (r14 * 2.0)
			r9 = floor(r11)
			r11 = (r3 + (-0.17000000178813934))
			r13 = (r3 + (-0.059999998658895493))
			r15 = fma(r11, 0.33333336092807747, 0.80000001192092896)
			r16 = fma(r11, 0, 1)
			r17 = fma(1.1818181048493761, r13, 0.67000001668930054)
			r18 = fma(0, r13, 1)
			r19 = fma(1.1818181048493761, r13, 0.67000001668930054)
			r13 = fma(r11, 0.33333336092807747, 0.80000001192092896)
			r11 = (r7 < 0.0)
			r20 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0)
			r21 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.059999998658895493)
			r22 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.34999999403953552))
			r23 = (r7 > 0.0)
			r7 = (r23 and 1.0 or 0.0)
			r23 = (r9 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r21, (-0.52999997138977051), 0.52999997138977051)
			r25 = (r9 > 0.0)
			r9 = (r25 and 1.0 or 0.0)
			r25 = fma(r21, (-1), 1)
			r26 = fma(r21, (-0.52999997138977051), 0.52999997138977051)
			r27 = (0.0 - r22)
			r28 = fma(r21, r27, r21)
			r27 = fma(r11, 0.21538459140168162, 0.86000001430511475)
			r21 = fma(r11, 0, 1)
			r29 = fma(r11, 0.21538459140168162, 0.86000001430511475)
			r11 = (0.0 - r20)
			r20 = (r11 + r7)
			r7 = (r4 + r12)
			r11 = (r12 + r14)
			r30 = fma(r10, r28, r23)
			r10 = fma(r6, r28, r25)
			r25 = (r4 + r14)
			r6 = (0.0 - r24)
			r24 = (r6 + r9)
			r6 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r3 >= 0.17000000178813934)
			r9 = (r11 and 1.0 or 0.0)
			r11 = fma(r25, 0.5, (-0.5))
			r25 = (r6 * 0)
			r6 = (r7 * 0.034906584769487381)
			r7 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = (r3 >= 0.34999999403953552)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r9)
			r34 = fma(r22, r32, r22)
			r22 = (r11 * 0)
			r11 = fma(r8, r28, r26)
			r28 = (r1 * (-0.32192807338953117))
			r8 = fma(r25, 2.0, 0)
			r25 = (0.0 - r33)
			r26 = fma(r9, r25, r9)
			r9 = fma(r17, r34, r30)
			r17 = (r20 * 0)
			r20 = fma(r22, 2.0, 0)
			r22 = fma(r19, r34, r11)
			r11 = (r2 * 0)
			r2 = fma(r6, 2.0, 0.052359879016876221)
			r6 = (r24 * 0)
			r24 = fma(r18, r34, r10)
			r34 = fma(r15, r26, r9)
			r15 = (r8 * r17)
			r9 = exp2(r28)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = fma(r13, r26, r22)
			r22 = (r20 * r11)
			r13 = (r2 * r6)
			r18 = (r11 * r31)
			r11 = fma(r16, r26, r24)
			r16 = (r17 * r7)
			r17 = (r6 * r23)
			r6 = fma(r15, (-2.0), r8)
			r15 = A.ScaleAttr[2]
			r8 = (0.0 - r3)
			r24 = fma(r33, r8, r33)
			r33 = fma(r18, (-2.0), r31)
			r31 = fma(r22, (-2.0), r20)
			r20 = fma(r16, (-2.0), r7)
			r7 = fma(r17, (-2.0), r23)
			r23 = (r14 + (-0.5))
			r14 = (r4 + (-0.5))
			r4 = fma(r27, r24, r34)
			r27 = (r12 + (-0.5))
			r12 = fma(r9, (-5.0000002980232416), 5.0000002980232416)
			r9 = fma(r13, (-2.0), r2)
			r2 = A.ScaleAttr[3]
			r13 = fma(r21, r24, r11)
			r21 = fma(r23, 0, r33)
			r23 = fma(r14, 0, r20)
			r20 = fma(r29, r24, r28)
			r29 = fma(r27, 6.2831854820251465, r7)
			r7 = fma(r3, 1, r4)
			r4 = (r1 + D[2][4])
			r1 = fma(r3, 1, r13)
			r13 = fma(r6, r12, r23)
			r6 = A.ScaleAttr[4]
			r23 = fma(r3, 1, r20)
			r20 = fma(r9, r12, r29)
			r9 = A.LocalVecAttr[1]
			r29 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r27 = (r5 * r7)
			r5 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r28 = fma(r31, r12, r21)
			r12 = (r4 * r4)
			r31 = (r1 * r15)
			r15 = sin(r13)
			r1 = (r12 * 0)
			r12 = sin(r28)
			r21 = cos(r28)
			K[9] = (r31 * D[3][3])
			r31 = cos(r13)
			r13 = cos(r20)
			r28 = (r23 * r2)
			r23 = sin(r20)
			K[28] = (r27 * D[3][2])
			r27 = (r1 * 0.5)
			r20 = (r27 * (-1))
			r27 = (r1 * 0.5)
			r2 = (r27 * 0)
			r27 = (r1 * 0.5)
			r1 = (r27 * 0)
			r27 = fma(r4, r9, r1)
			K[30] = (r28 * D[3][4])
			K[7] = (r21 * r13)
			K[25] = (0.0 - r12)
			K[27] = (r21 * r31)
			r28 = (r31 * r13)
			r1 = (r15 * r23)
			r9 = fma(r4, r29, r20)
			r20 = (r31 * r23)
			r31 = (r15 * r13)
			K[10] = (r21 * r23)
			K[13] = fma(r12, r28, r1)
			K[12] = (r21 * r15)
			r15 = fma(r4, r3, r2)
			r2 = (0.0 - r31)
			K[16] = fma(r12, r20, r2)
			r2 = fma(r27, r6, r5)
			r27 = (0.0 - r20)
			K[19] = fma(r12, r31, r27)
			r31 = fma(r9, r6, r7)
			K[21] = fma(r12, r1, r28)
			r28 = (r2 * D[4][1])
			r1 = (r2 * D[6][1])
			r12 = (r2 * D[5][1])
			r2 = fma(r15, r6, r24)
			r24 = fma(r31, D[4][2], r28)
			r28 = fma(r31, D[5][2], r12)
			r12 = fma(r2, D[4][3], r24)
			r24 = fma(r31, D[6][2], r1)
			r1 = fma(r2, D[5][3], r28)
			K[15] = (r12 + D[4][4])
			r12 = fma(r2, D[6][3], r24)
			K[18] = (r1 + D[5][4])
			K[14] = (r12 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r5 = (K[9] * r8)
			r8 = (K[28] * r6)
			r6 = (r5 * K[25])
			r9 = (K[30] * r7)
			r7 = fma(r8, K[7], r6)
			r6 = (r5 * K[27])
			r10 = fma(K[10], r9, r7)
			r7 = fma(r8, K[13], r6)
			r6 = (r5 * K[12])
			r11 = (0.0 * r5)
			r5 = (0.0 + r10)
			r10 = fma(K[16], r9, r7)
			r7 = fma(r8, K[19], r6)
			r6 = (r5 * K[29])
			r12 = (0.0 + r10)
			r10 = fma(0.0, r8, r11)
			r11 = fma(K[21], r9, r7)
			r7 = (r5 * K[24])
			r8 = fma(r12, K[23], r6)
			r6 = fma(0.0, r9, r10)
			r10 = (0.0 + r11)
			r11 = (r5 * K[17])
			r5 = fma(r12, K[8], r7)
			r7 = fma(r10, K[20], r8)
			r8 = (r6 + 1.0)
			r6 = fma(r12, K[26], r11)
			r12 = fma(r10, K[11], r5)
			r5 = fma(K[15], r8, r7)
			r7 = fma(r10, K[22], r6)
			r6 = fma(K[18], r8, r12)
			r12 = (r5 * W[0][1])
			r10 = (r5 * W[2][1])
			r11 = fma(K[14], r8, r7)
			r8 = (r5 * W[1][1])
			r7 = fma(r6, W[0][2], r12)
			r12 = fma(r6, W[2][2], r10)
			r10 = (r5 * W[3][1])
			r9 = (r5 * W[9][1])
			r13 = (r5 * W[8][1])
			r14 = fma(r6, W[1][2], r8)
			r8 = fma(r11, W[0][3], r7)
			r7 = fma(r11, W[2][3], r12)
			r12 = fma(r6, W[9][2], r9)
			r9 = fma(r6, W[8][2], r13)
			r13 = fma(r11, W[1][3], r14)
			r14 = (r8 + W[0][4])
			r8 = fma(r6, W[3][2], r10)
			r10 = (r7 + W[2][4])
			r7 = fma(r11, W[8][3], r9)
			r9 = (r13 + W[1][4])
			r13 = (r14 * W[7][1])
			r15 = fma(r11, W[3][3], r8)
			r8 = (r10 + 0.10000000149011612)
			r10 = (r14 * W[6][1])
			r14 = fma(r9, W[7][2], r13)
			r13 = (r15 + W[3][4])
			r15 = fma(r9, W[6][2], r10)
			r9 = (r5 * W[11][1])
			r5 = fma(r8, W[7][3], r14)
			r14 = fma(r8, W[6][3], r15)
			r15 = fma(r6, W[11][2], r9)
			r9 = fma(r11, W[9][3], r12)
			r12 = fma(r13, W[7][4], r5)
			r5 = (1.0 / r12)
			r12 = fma(r13, W[6][4], r14)
			r13 = fma(r11, W[11][3], r15)
			r11 = (r9 + W[9][4])
			r9 = (r13 + W[11][4])
			r13 = (r7 + W[8][4])
			r7 = (r12 * r5)
			r4 = r13
			r3 = r11
			r11 = (r7 * r9)
			r1 = r11
			r2 = r9
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

