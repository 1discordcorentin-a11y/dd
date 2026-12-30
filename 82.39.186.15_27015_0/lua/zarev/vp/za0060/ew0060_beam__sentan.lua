-- oink.industries
-- lua source: lua/zarev/vp/za0060/ew0060_beam__sentan.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[30] = r6
			else
				K[30] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[25] = r6
			else
				K[25] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r7 < 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.059999998658895493))
			r12 = (r7 > 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r9 = (0.0 - r10)
			r10 = (r9 + r7)
			r7 = (r3 >= 0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.17000000178813934))
			r6 = fma(1.1818181048493761, r5, 0.67000001668930054)
			r13 = fma(0, r5, 1)
			r14 = fma(1.1818181048493761, r5, 0.67000001668930054)
			r5 = (r11 * 2.0)
			r15 = (r3 >= 0.059999998658895493)
			r16 = (r15 and 1.0 or 0.0)
			r15 = floor(r5)
			r5 = fma(r12, 2.3333341404795829, 0.52999997138977051)
			r17 = fma(r12, 0, 1)
			r18 = fma(r12, 2.3333341404795829, 0.52999997138977051)
			r12 = (r2 * 2.0)
			r19 = fma(r7, 0.33333336092807747, 0.80000001192092896)
			r20 = floor(r12)
			r12 = fma(r7, 0, 1)
			r21 = fma(r9, (-0.52999997138977051), 0.52999997138977051)
			r22 = fma(r9, (-1), 1)
			r23 = fma(r7, 0.33333336092807747, 0.80000001192092896)
			r7 = fma(r9, (-0.52999997138977051), 0.52999997138977051)
			r24 = (r3 + (-0.34999999403953552))
			r25 = (0.0 - r16)
			r26 = fma(r9, r25, r9)
			r9 = (r15 < 0.0)
			r25 = (r9 and 1.0 or 0.0)
			r9 = fma(r24, 0.21538459140168162, 0.86000001430511475)
			r27 = fma(r24, 0, 1)
			r28 = fma(r24, 0.21538459140168162, 0.86000001430511475)
			r24 = fma(r5, r26, r21)
			r21 = (r4 + r2)
			r5 = (r2 + r11)
			r29 = (r15 > 0.0)
			r15 = (r29 and 1.0 or 0.0)
			r29 = fma(r17, r26, r22)
			r17 = (r20 < 0.0)
			r22 = (r17 and 1.0 or 0.0)
			r17 = fma(r18, r26, r7)
			r7 = fma(r21, 0.5, (-0.5))
			r21 = fma(r5, 0.5, (-0.5))
			r5 = (r20 > 0.0)
			r20 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r25)
			r25 = (r5 + r15)
			r15 = (r3 >= 0.17000000178813934)
			r5 = (r15 and 1.0 or 0.0)
			r15 = (r7 * 0)
			r7 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r30 = (r21 * 0.034906584769487381)
			r21 = (0.0 - r22)
			r22 = (r21 + r20)
			r20 = (r4 + r11)
			r21 = (r3 >= 0.34999999403953552)
			r31 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r5)
			r32 = fma(r16, r21, r16)
			r16 = (r1 * (-0.32192807338953117))
			r21 = fma(r15, 2.0, 0)
			r15 = fma(r30, 2.0, 0.052359879016876221)
			r30 = fma(r20, 0.5, (-0.5))
			r20 = (0.0 - r31)
			r33 = fma(r5, r20, r5)
			r20 = fma(r13, r32, r29)
			r13 = fma(r14, r32, r17)
			r14 = fma(r6, r32, r24)
			r6 = (r22 * 0)
			r22 = (r30 * 0)
			r30 = (r25 * 0)
			r25 = fma(r12, r33, r20)
			r20 = (r10 * 0)
			r10 = fma(r23, r33, r13)
			r13 = A.ScaleAttr[2]
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = fma(r22, 2.0, 0)
			r22 = fma(r19, r33, r14)
			r33 = exp2(r16)
			r16 = (r15 * r30)
			r19 = (r6 * r7)
			r14 = (r21 * r6)
			r6 = (r23 * r20)
			r12 = (r30 * r18)
			r30 = (0.0 - r3)
			r32 = fma(r31, r30, r31)
			r31 = (r20 * r26)
			r20 = fma(r19, (-2.0), r7)
			r7 = fma(r14, (-2.0), r21)
			r21 = fma(r16, (-2.0), r15)
			r15 = fma(r12, (-2.0), r18)
			r18 = fma(r9, r32, r22)
			r9 = fma(r31, (-2.0), r26)
			r26 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r11 + (-0.5))
			r11 = fma(r27, r32, r25)
			r27 = A.ScaleAttr[4]
			r25 = fma(r33, (-5.0000002980232416), 5.0000002980232416)
			r33 = fma(r26, 0, r20)
			r26 = fma(r4, 6.2831854820251465, r15)
			r15 = fma(r6, (-2.0), r23)
			r23 = fma(r28, r32, r10)
			r28 = A.ScaleAttr[3]
			r10 = fma(r2, 0, r9)
			r2 = fma(r3, 1, r11)
			r11 = (r1 + D[2][4])
			r1 = fma(r7, r25, r33)
			r33 = fma(r21, r25, r26)
			r26 = fma(r3, 1, r23)
			r23 = fma(r15, r25, r10)
			r15 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r21 = (r2 * r13)
			r13 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r9 = (r11 * r11)
			r32 = fma(r3, 1, r18)
			r3 = cos(r23)
			r18 = (r9 * 0)
			r9 = sin(r23)
			r23 = cos(r1)
			K[14] = (r21 * D[3][3])
			r21 = sin(r1)
			r1 = (r8 * r32)
			r32 = cos(r33)
			r8 = (r26 * r28)
			r26 = sin(r33)
			r33 = (r18 * 0.5)
			r28 = (r33 * 0)
			r33 = (r18 * 0.5)
			r6 = (r33 * 0)
			r33 = (r18 * 0.5)
			r18 = (r33 * (-1))
			K[21] = (r1 * D[3][2])
			r1 = fma(r11, r15, r6)
			K[7] = (r3 * r32)
			K[8] = (0.0 - r9)
			K[26] = (r8 * D[3][4])
			K[28] = (r3 * r23)
			r8 = (r23 * r32)
			r15 = (r21 * r26)
			r6 = (r23 * r26)
			r23 = (r21 * r32)
			K[9] = (r3 * r26)
			K[13] = (r3 * r21)
			K[15] = fma(r9, r8, r15)
			r3 = fma(r11, r25, r18)
			r18 = fma(r11, r10, r28)
			r11 = (0.0 - r23)
			K[18] = fma(r9, r6, r11)
			r11 = (0.0 - r6)
			K[16] = fma(r9, r23, r11)
			r11 = fma(r1, r27, r13)
			K[19] = fma(r9, r15, r8)
			r8 = fma(r3, r27, r2)
			r2 = (r11 * D[4][1])
			r3 = (r11 * D[6][1])
			r9 = (r11 * D[5][1])
			r11 = fma(r18, r27, r7)
			r7 = fma(r8, D[4][2], r2)
			r2 = fma(r8, D[5][2], r9)
			r9 = fma(r11, D[4][3], r7)
			r7 = fma(r8, D[6][2], r3)
			r3 = fma(r11, D[5][3], r2)
			K[17] = (r9 + D[4][4])
			r9 = fma(r11, D[6][3], r7)
			K[24] = (r3 + D[5][4])
			K[22] = (r9 + D[6][4])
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
			r5 = (K[14] * r8)
			r8 = (K[21] * r6)
			r6 = (r5 * K[8])
			r9 = fma(r8, K[7], r6)
			r6 = (K[26] * r7)
			r7 = (r5 * K[28])
			r10 = (r5 * K[13])
			r11 = fma(r8, K[15], r7)
			r7 = fma(K[9], r6, r9)
			r9 = fma(r8, K[16], r10)
			r10 = (0.0 * r5)
			r5 = fma(K[18], r6, r11)
			r11 = (0.0 + r7)
			r7 = fma(K[19], r6, r9)
			r9 = (0.0 + r5)
			r5 = (r11 * K[29])
			r12 = fma(0.0, r8, r10)
			r8 = (r11 * K[30])
			r10 = (0.0 + r7)
			r7 = fma(r9, K[23], r5)
			r5 = fma(0.0, r6, r12)
			r12 = (r11 * K[27])
			r11 = fma(r9, K[25], r8)
			r8 = fma(r10, K[20], r7)
			r7 = (r5 + 1.0)
			r5 = fma(r9, K[11], r12)
			r9 = fma(r10, K[12], r11)
			r11 = fma(K[17], r7, r8)
			r8 = fma(r10, K[10], r5)
			r5 = fma(K[24], r7, r9)
			r9 = (r11 * W[0][1])
			r10 = (r11 * W[1][1])
			r12 = fma(K[22], r7, r8)
			r7 = (r11 * W[2][1])
			r8 = fma(r5, W[0][2], r9)
			r9 = fma(r5, W[1][2], r10)
			r10 = (r11 * W[3][1])
			r6 = (r11 * W[9][1])
			r13 = (r11 * W[8][1])
			r14 = fma(r5, W[2][2], r7)
			r7 = fma(r12, W[0][3], r8)
			r8 = fma(r12, W[1][3], r9)
			r9 = fma(r5, W[3][2], r10)
			r10 = fma(r5, W[9][2], r6)
			r6 = fma(r5, W[8][2], r13)
			r13 = fma(r12, W[2][3], r14)
			r14 = (r7 + W[0][4])
			r7 = (r8 + W[1][4])
			r8 = fma(r12, W[3][3], r9)
			r9 = fma(r12, W[9][3], r10)
			r10 = fma(r12, W[8][3], r6)
			r6 = (r13 + W[2][4])
			r13 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r8 + W[3][4])
			r8 = (r9 + W[9][4])
			r9 = (r10 + W[8][4])
			r3 = r8
			r8 = (r6 + 0.10000000149011612)
			r4 = r9
			r9 = fma(r7, W[7][2], r13)
			r13 = fma(r7, W[6][2], r15)
			r15 = (r11 * W[11][1])
			r11 = fma(r8, W[7][3], r9)
			r9 = fma(r8, W[6][3], r13)
			r13 = fma(r5, W[11][2], r15)
			r5 = fma(r14, W[7][4], r11)
			r11 = fma(r14, W[6][4], r9)
			r9 = (1.0 / r5)
			r5 = fma(r12, W[11][3], r13)
			r13 = (r5 + W[11][4])
			r2 = r13
			r5 = (r11 * r9)
			r9 = (r5 * r13)
			r1 = r9
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

