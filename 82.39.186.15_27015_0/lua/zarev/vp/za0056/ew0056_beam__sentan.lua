-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_beam__sentan.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[25] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r5 = 0
			end
			K[30] = r5
			if (not r12) then
				r2 = 0
			end
			K[19] = r2
			if r9 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r13 * D[8][1])
				K[30] = r10
			end
			if r11 then
				r10 = (r13 * D[9][1])
				K[29] = r10
			else
				K[29] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r6 = r10
			else
				r6 = 0
			end
			K[9] = r6
			if r12 then
				r6 = (r2 * D[9][2])
				r10 = r6
			else
				r10 = 0
			end
			r6 = (r8 + r7)
			K[18] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[25] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[19] = r11
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[14] = r5
			if r9 then
				r12 = (r5 * D[8][3])
				K[12] = r12
			else
				K[12] = 0
			end
			if r9 then
				r12 = (r5 * D[9][3])
				K[22] = r12
			else
				K[22] = 0
			end
			if r9 then
				r9 = (r5 * D[10][3])
				K[14] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[3]
			r5 = A.RandomAttr[2]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r11 < 0.0)
			r2 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.17000000178813934))
			r13 = (r11 > 0.0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r10 = fma(r12, 0.33333336092807747, 0.80000001192092896)
			r7 = (0.0 - r2)
			r2 = (r7 + r11)
			r11 = (r9 * 2.0)
			r7 = fma(r12, 0, 1)
			r8 = floor(r11)
			r11 = fma(r12, 0.33333336092807747, 0.80000001192092896)
			r12 = (r3 + (-0.059999998658895493))
			r14 = fma(r13, 2.3333341404795829, 0.52999997138977051)
			r15 = fma(r13, 0, 1)
			r16 = fma(r13, 2.3333341404795829, 0.52999997138977051)
			r13 = (r3 >= 0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = (r5 * 2.0)
			r18 = fma(1.1818181048493761, r12, 0.67000001668930054)
			r19 = (r3 >= 0.059999998658895493)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(0, r12, 1)
			r21 = floor(r13)
			r13 = fma(1.1818181048493761, r12, 0.67000001668930054)
			r12 = fma(r17, (-0.52999997138977051), 0.52999997138977051)
			r22 = fma(r17, (-1), 1)
			r23 = fma(r17, (-0.52999997138977051), 0.52999997138977051)
			r24 = (r3 + (-0.34999999403953552))
			r25 = (0.0 - r20)
			r26 = fma(r17, r25, r17)
			r17 = (r8 < 0.0)
			r25 = (r17 and 1.0 or 0.0)
			r17 = fma(r24, 0.21538459140168162, 0.86000001430511475)
			r27 = (r8 > 0.0)
			r8 = (r27 and 1.0 or 0.0)
			r27 = fma(r24, 0, 1)
			r28 = fma(r24, 0.21538459140168162, 0.86000001430511475)
			r24 = fma(r14, r26, r12)
			r12 = (r4 + r5)
			r14 = (0.0 - r25)
			r25 = (r14 + r8)
			r8 = (r21 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r5 + r9)
			r29 = (r21 > 0.0)
			r21 = (r29 and 1.0 or 0.0)
			r29 = (r1 * (-0.32192807338953117))
			r30 = (r3 >= 0.17000000178813934)
			r31 = (r30 and 1.0 or 0.0)
			r30 = fma(r12, 0.5, (-0.5))
			r12 = (r3 >= 0.34999999403953552)
			r32 = (r12 and 1.0 or 0.0)
			r12 = fma(r8, 0.5, (-0.5))
			r8 = (0.0 - r14)
			r14 = (r8 + r21)
			r8 = (r4 + r9)
			r21 = (0.0 - r31)
			r33 = fma(r20, r21, r20)
			r20 = exp2(r29)
			r29 = (r30 * 0)
			r30 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = fma(r15, r26, r22)
			r22 = fma(r16, r26, r23)
			r16 = A.ScaleAttr[4]
			r26 = fma(r8, 0.5, (-0.5))
			r8 = (r12 * 0.034906584769487381)
			r12 = fma(r18, r33, r24)
			r24 = (0.0 - r32)
			r18 = fma(r31, r24, r31)
			r31 = fma(r29, 2.0, 0)
			r29 = (r14 * 0)
			r14 = (r26 * 0)
			r26 = fma(r8, 2.0, 0.052359879016876221)
			r8 = fma(r19, r33, r35)
			r35 = A.ScaleAttr[2]
			r19 = fma(r10, r18, r12)
			r12 = (r25 * 0)
			r25 = (r31 * r29)
			r10 = fma(r14, 2.0, 0)
			r14 = (r2 * 0)
			r2 = fma(r13, r33, r22)
			r33 = fma(r7, r18, r8)
			r8 = (r26 * r12)
			r7 = fma(r25, (-2.0), r31)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (r10 * r14)
			r31 = (r29 * r30)
			r29 = (r12 * r21)
			r12 = fma(r11, r18, r2)
			r11 = (r14 * r34)
			r14 = (0.0 - r3)
			r18 = fma(r32, r14, r32)
			r32 = fma(r8, (-2.0), r26)
			r26 = fma(r25, (-2.0), r10)
			r10 = fma(r31, (-2.0), r30)
			r30 = fma(r29, (-2.0), r21)
			r21 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = fma(r27, r18, r33)
			r33 = A.ScaleAttr[3]
			r27 = fma(r20, (-5.0000002980232416), 5.0000002980232416)
			r20 = fma(r11, (-2.0), r34)
			r34 = (r9 + (-0.5))
			r9 = fma(r17, r18, r19)
			r19 = fma(r21, 0, r10)
			r21 = fma(r28, r18, r12)
			r18 = fma(r4, 6.2831854820251465, r30)
			r4 = fma(r3, 1, r5)
			r5 = fma(r34, 0, r20)
			r34 = (r1 + D[2][4])
			r1 = fma(r7, r27, r19)
			r19 = fma(r3, 1, r21)
			r21 = fma(r32, r27, r18)
			r18 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r20 = (r4 * r35)
			r35 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r12 = fma(r26, r27, r5)
			r5 = (r34 * r34)
			r27 = fma(r3, 1, r9)
			r9 = cos(r1)
			r3 = sin(r1)
			r1 = (r5 * 0)
			r5 = cos(r12)
			r26 = sin(r12)
			K[13] = (r20 * D[3][3])
			r20 = cos(r21)
			r12 = (r6 * r27)
			r27 = sin(r21)
			r21 = (r19 * r33)
			r19 = (r1 * 0.5)
			r33 = (r19 * 0)
			r19 = (r1 * 0.5)
			r6 = (r19 * 0)
			r19 = (r1 * 0.5)
			r1 = (r19 * (-1))
			K[21] = (r12 * D[3][2])
			r12 = fma(r34, r18, r6)
			K[7] = (r5 * r9)
			r18 = (r3 * r27)
			r6 = (r9 * r20)
			K[26] = (r21 * D[3][4])
			K[27] = (r5 * r20)
			K[28] = (0.0 - r26)
			r21 = fma(r34, r32, r1)
			K[8] = fma(r26, r6, r18)
			r1 = (r9 * r27)
			r9 = (r3 * r20)
			K[11] = (r5 * r27)
			K[10] = (r5 * r3)
			r3 = (0.0 - r9)
			K[17] = fma(r26, r1, r3)
			r3 = (0.0 - r1)
			K[15] = fma(r26, r9, r3)
			r3 = fma(r12, r16, r35)
			r12 = fma(r34, r7, r33)
			K[24] = fma(r26, r18, r6)
			r6 = fma(r21, r16, r4)
			r4 = (r3 * D[4][1])
			r21 = (r3 * D[6][1])
			r26 = fma(r12, r16, r30)
			r16 = (r3 * D[5][1])
			r3 = fma(r6, D[4][2], r4)
			r4 = fma(r6, D[5][2], r16)
			r16 = fma(r26, D[4][3], r3)
			r3 = fma(r6, D[6][2], r21)
			r21 = fma(r26, D[5][3], r4)
			K[16] = (r16 + D[4][4])
			r16 = fma(r26, D[6][3], r3)
			K[20] = (r21 + D[5][4])
			K[23] = (r16 + D[6][4])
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
			r5 = (K[13] * r8)
			r8 = (K[21] * r6)
			r6 = (r5 * K[28])
			r9 = (r5 * K[7])
			r10 = (K[26] * r7)
			r7 = fma(r8, K[27], r6)
			r6 = fma(r8, K[8], r9)
			r9 = (r5 * K[10])
			r11 = fma(K[11], r10, r7)
			r7 = fma(K[17], r10, r6)
			r6 = fma(r8, K[15], r9)
			r9 = (0.0 + r11)
			r11 = (0.0 * r5)
			r5 = fma(K[24], r10, r6)
			r6 = (0.0 + r7)
			r7 = (r9 * K[30])
			r12 = fma(0.0, r8, r11)
			r8 = (r9 * K[29])
			r11 = (0.0 + r5)
			r5 = fma(r6, K[9], r7)
			r7 = fma(0.0, r10, r12)
			r12 = (r9 * K[25])
			r9 = fma(r6, K[18], r8)
			r8 = fma(r11, K[12], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r6, K[19], r12)
			r12 = fma(r11, K[22], r9)
			r9 = fma(K[16], r5, r8)
			r8 = fma(r11, K[14], r7)
			r7 = fma(K[20], r5, r12)
			r12 = (r9 * W[0][1])
			r11 = (r9 * W[1][1])
			r6 = fma(K[23], r5, r8)
			r5 = (r9 * W[2][1])
			r8 = fma(r7, W[0][2], r12)
			r12 = fma(r7, W[1][2], r11)
			r11 = (r9 * W[3][1])
			r10 = (r9 * W[9][1])
			r13 = (r9 * W[8][1])
			r14 = fma(r7, W[2][2], r5)
			r5 = fma(r6, W[0][3], r8)
			r8 = fma(r6, W[1][3], r12)
			r12 = fma(r7, W[3][2], r11)
			r11 = fma(r7, W[8][2], r13)
			r13 = fma(r6, W[2][3], r14)
			r14 = (r5 + W[0][4])
			r5 = (r8 + W[1][4])
			r8 = fma(r6, W[3][3], r12)
			r12 = fma(r6, W[8][3], r11)
			r11 = (r13 + W[2][4])
			r13 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r8 + W[3][4])
			r8 = (r11 + 0.10000000149011612)
			r11 = fma(r5, W[7][2], r13)
			r13 = fma(r5, W[6][2], r15)
			r15 = (r9 * W[11][1])
			r9 = fma(r8, W[7][3], r11)
			r11 = fma(r8, W[6][3], r13)
			r8 = fma(r7, W[11][2], r15)
			r15 = fma(r7, W[9][2], r10)
			r10 = fma(r14, W[7][4], r9)
			r9 = fma(r14, W[6][4], r11)
			r11 = (1.0 / r10)
			r10 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[9][3], r15)
			r6 = (r10 + W[11][4])
			r10 = (r8 + W[9][4])
			r8 = (r12 + W[8][4])
			r12 = (r9 * r11)
			r2 = r8
			r3 = r10
			r10 = (r12 * r6)
			r1 = r10
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

