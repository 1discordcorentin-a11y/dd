-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_bullet__coreball_rim.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r3 = (r1 + 0)
			r4 = (r2 * 0)
			r5 = fma(r3, 0.125, r4)
			r4 = (D[9][1] * D[9][1])
			r3 = (D[10][1] * D[10][1])
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[10][2], D[10][2], r3)
			r3 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[8][2], D[8][2], r6)
			r6 = (r5 * 6.28318548)
			r8 = fma(D[9][3], D[9][3], r3)
			r3 = sqrt(r8)
			r9 = cos(r6)
			r6 = fma(D[8][3], D[8][3], r4)
			r4 = floor(r5)
			r10 = fma(D[10][3], D[10][3], r7)
			r7 = sqrt(r6)
			r11 = sqrt(r10)
			r12 = (r3 > 0.0)
			r3 = A.ScaleAttr[1]
			r13 = fma(r9, 0.5, 0.5)
			r9 = (0.0 - r4)
			r4 = (r5 + r9)
			r9 = r8
			r5 = r6
			r14 = r10
			r15 = r3
			if r12 then
				r16 = rsq(r8)
				r9 = r16
			end
			r16 = (r7 > 0.0)
			r7 = fma(r13, (-0.10000000149011612), 1.0)
			r13 = (r11 > 0.0)
			r11 = (r4 >= 0.5)
			r8 = (r11 and 1.0 or 0.0)
			r11 = fma(r4, (-0.10000000149011612), 1.0)
			if r16 then
				r4 = rsq(r6)
				r5 = r4
			end
			if r13 then
				r4 = rsq(r10)
				r14 = r4
			end
			r4 = fma(r8, (-0.10000000149011612), 0.10000000149011612)
			r8 = (r7 * 1)
			if r12 then
				r7 = (r9 * D[10][2])
				r10 = r7
			else
				r10 = 0.10000000149011612
			end
			r7 = mn(0.0, r2)
			r6 = r7
			K[27] = r10
			if (not r16) then
				r10 = 0
			else
				r10 = 1
			end
			r17 = abs(r11)
			r11 = (r17 + (-0.0))
			r17 = (0.0 - r4)
			r4 = (r17 + 1.0)
			r17 = (r7 + (-0.0))
			r7 = clamp(r17, 0.0, 1.0)
			K[22] = r10
			if r16 then
				r10 = (r5 * D[10][1])
				K[22] = r10
			end
			if r12 then
				r10 = (r9 * D[9][2])
				r6 = r10
			end
			K[13] = r6
			if r13 then
				r6 = (r14 * D[8][3])
				r10 = r6
			else
				r10 = 0
			end
			r6 = fma(0, r11, r8)
			r8 = abs(r4)
			r4 = (r8 + (-0.0))
			r8 = (r7 + r3)
			r3 = r6
			K[26] = r10
			if r16 then
				r10 = (r5 * D[8][1])
				r7 = r10
			else
				r7 = 0
			end
			K[23] = r7
			if r12 then
				r7 = (r9 * D[8][2])
				r15 = r7
			end
			K[31] = r15
			if r13 then
				r15 = (r14 * D[9][3])
				r7 = r15
			else
				r7 = 0
			end
			K[9] = r7
			if r13 then
				r7 = (r14 * D[10][3])
				r14 = r7
			else
				r14 = 0
			end
			r7 = fma(0, r4, r6)
			K[24] = r14
			if r16 then
				r14 = (r5 * D[9][1])
				r3 = r14
			end
			K[21] = r3
			if (not r16) then
				K[21] = 0
			end
			if (not r16) then
				K[23] = 0
			end
			if (not r12) then
				K[27] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r12) then
				K[31] = 0
			end
			if (not r13) then
				K[24] = 0
			end
			if (not r13) then
				K[9] = 0
			end
			if (not r13) then
				K[26] = 0
			end
			r13 = (r2 * 0)
			r12 = fma(r13, 15, r1)
			r13 = (r12 * 0.066666666666666666)
			r12 = floor(r13)
			r16 = (0.0 - r12)
			r12 = (r13 + r16)
			r16 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r3 = (r2 + r16)
			r14 = (r16 + r13)
			r5 = (r2 + r13)
			r4 = fma(r3, 0.5, (-0.5))
			r3 = fma(r14, 0.5, (-0.5))
			r14 = fma(r5, 0.5, (-0.5))
			r5 = (r2 * 2.0)
			r6 = floor(r5)
			r5 = (r16 * 2.0)
			r15 = floor(r5)
			r5 = (r6 > 0.0)
			r9 = (r5 and 1.0 or 0.0)
			r5 = (r6 < 0.0)
			r6 = (r5 and 1.0 or 0.0)
			r5 = (r12 + (-0.17000000178813934))
			r10 = (0.0 - r6)
			r6 = (r9 + r10)
			r9 = (r13 * 2.0)
			r10 = floor(r9)
			r9 = fma(0, r5, 1)
			r11 = fma((-0.39130422670133841), r5, 0.75999999046325684)
			r17 = fma(0.52173914170220104, r5, 0.87999999523162842)
			r5 = (r12 + (-0.40000000596046448))
			r18 = (r12 + (-0.62000000476837158))
			r19 = (r12 + 0)
			r20 = fma(0, r5, 1)
			r21 = fma(0.40909079209832055, r5, 0.67000001668930054)
			r22 = fma(0, r5, 1)
			r5 = fma(r18, 0, 1)
			r23 = fma(r18, 0.90909098298097502, 0.75999999046325684)
			r24 = fma(r18, (-0.86363647447146252), 1)
			r18 = fma(r19, 0, 1)
			r25 = (r10 > 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(r19, (-1.4117647471312418), 1)
			r27 = (r10 < 0.0)
			r10 = (r27 and 1.0 or 0.0)
			r27 = fma(r19, 0.2352942413937249, 0.8399999737739563)
			r19 = (r12 + (-0.8399999737739563))
			r28 = (r15 > 0.0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(r19, 0, 1)
			r30 = fma(r19, 0.2500000931322422, 0.95999997854232788)
			r31 = fma(r19, 0.18749979045245505, 0.81000000238418579)
			r19 = (0.0 - r10)
			r10 = (r26 + r19)
			r19 = (r12 >= 0)
			r26 = (r19 and 1.0 or 0.0)
			r19 = (r15 < 0.0)
			r15 = (r19 and 1.0 or 0.0)
			r19 = (r12 >= 0.17000000178813934)
			r32 = (r19 and 1.0 or 0.0)
			r19 = fma(r26, (-1), 1)
			r33 = fma(r26, (-1), 1)
			r34 = fma(r26, (-0.8399999737739563), 0.8399999737739563)
			r35 = (0.0 - r15)
			r15 = (r29 + r35)
			r35 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r37 = (0.0 - r32)
			r38 = fma(r26, r37, r26)
			r37 = (r4 * 0)
			r4 = (r12 >= 0.40000000596046448)
			r26 = (r4 and 1.0 or 0.0)
			r4 = (r3 * 0)
			r3 = (r14 * 0)
			r14 = fma(r18, r38, r19)
			r19 = (0.0 - r26)
			r18 = fma(r32, r19, r32)
			r32 = fma(r27, r38, r34)
			r34 = (r12 >= 0.62000000476837158)
			r27 = (r34 and 1.0 or 0.0)
			r34 = fma(r25, r38, r33)
			r38 = fma(r37, 2.0, 0)
			r37 = fma(r4, 2.0, 0)
			r4 = fma(r9, r18, r14)
			r9 = fma(r17, r18, r32)
			r17 = (0.0 - r27)
			r32 = fma(r26, r17, r26)
			r26 = (r6 * 0)
			r6 = fma(r3, 2.0, 0)
			r3 = (r15 * 0)
			r15 = fma(r11, r18, r34)
			r11 = A.ScaleAttr[3]
			r18 = fma(r20, r32, r4)
			r20 = A.ScaleAttr[4]
			r4 = (r6 * r26)
			r34 = (r38 * r3)
			r17 = (r26 * r36)
			r26 = fma(r22, r32, r9)
			r22 = fma(r21, r32, r15)
			r21 = (r3 * r35)
			r3 = fma(r4, (-2.0), r6)
			r4 = A.ScaleAttr[2]
			r6 = fma(r34, (-2.0), r38)
			r34 = (r1 + D[2][4])
			r38 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r9 = (r10 * 0)
			r10 = fma(r17, (-2.0), r36)
			r36 = fma(r21, (-2.0), r35)
			r35 = (r12 >= 0.8399999737739563)
			r21 = (r35 and 1.0 or 0.0)
			r35 = (r13 + (-0.5))
			r13 = (r34 * r34)
			r17 = (r37 * r9)
			r14 = (r9 * r29)
			r9 = (r16 + (-0.5))
			r16 = (0.0 - r21)
			r33 = fma(r27, r16, r27)
			r27 = fma(r35, 0, r10)
			r10 = (r13 * 0)
			r13 = fma(r17, (-2.0), r37)
			r37 = (r12 >= 1)
			r12 = (r37 and 1.0 or 0.0)
			r37 = fma(r14, (-2.0), r29)
			r29 = fma(r5, r33, r18)
			r18 = fma(r23, r33, r22)
			r22 = fma(r24, r33, r26)
			r26 = (r2 + (-0.5))
			r2 = (r10 * 0.5)
			r33 = (r2 * 0)
			r2 = (r10 * 0.5)
			r24 = (r2 * 0)
			r2 = (0.0 - r12)
			r23 = fma(r21, r2, r21)
			r21 = (r10 * 0.5)
			r10 = (r21 * (-1))
			r21 = fma(r31, r23, r22)
			r31 = fma(r28, r23, r29)
			r29 = fma(r34, r38, r33)
			r33 = fma(r26, 0, r36)
			r26 = A.LocalPosAttr[1]
			r36 = A.LocalPosAttr[2]
			r38 = A.LocalPosAttr[3]
			r28 = fma(r9, 0, r37)
			r37 = fma(r3, r1, r27)
			r27 = fma(r12, 0.8399999737739563, r21)
			r21 = fma(r12, 1, r31)
			r31 = fma(r30, r23, r18)
			r30 = fma(r6, r1, r33)
			r33 = fma(r13, r1, r28)
			r13 = (r27 * r11)
			r27 = (r8 * r21)
			K[32] = sin(r37)
			r8 = fma(r12, 1, r31)
			r31 = fma(r34, r15, r24)
			r15 = cos(r37)
			r37 = sin(r30)
			r24 = (r7 * r13)
			r13 = cos(r33)
			r12 = fma(r34, r32, r10)
			r32 = cos(r30)
			r30 = (r7 * r27)
			r27 = sin(r33)
			r33 = (r8 * r4)
			K[30] = (r24 * D[3][4])
			K[11] = (r30 * D[3][2])
			r30 = (r7 * r33)
			r7 = fma(r29, r20, r26)
			K[15] = (r15 * r37)
			r29 = (r37 * r13)
			K[16] = (r15 * r32)
			r26 = (r32 * r13)
			r33 = (r32 * r27)
			r32 = (r37 * r27)
			r37 = (r15 * r27)
			K[29] = (r15 * r13)
			K[25] = (r30 * D[3][3])
			r30 = fma(K[32], r32, r26)
			r15 = (0.0 - r33)
			K[28] = fma(K[32], r29, r15)
			r15 = (0.0 - r29)
			r29 = fma(K[32], r33, r15)
			K[7] = fma(K[32], r26, r32)
			r32 = fma(r31, r20, r36)
			r31 = (r7 * D[4][1])
			K[8] = (0.0 - r37)
			r37 = (r7 * D[6][1])
			r36 = (r7 * D[5][1])
			K[10] = (0.0 - r29)
			r29 = fma(r12, r20, r38)
			r38 = fma(r32, D[4][2], r31)
			K[12] = (0.0 - r30)
			r30 = fma(r32, D[6][2], r37)
			r37 = fma(r32, D[5][2], r36)
			r36 = fma(r29, D[4][3], r38)
			r38 = fma(r29, D[5][3], r37)
			K[18] = (r36 + D[4][4])
			r36 = fma(r29, D[6][3], r30)
			K[20] = (r38 + D[5][4])
			K[19] = (r36 + D[6][4])
			r36 = (K[18] * W[11][1])
			r38 = (K[18] * W[10][1])
			r30 = fma(K[20], W[11][2], r36)
			r36 = fma(K[20], W[10][2], r38)
			r38 = fma(K[19], W[11][3], r30)
			r30 = fma(K[19], W[10][3], r36)
			r36 = (r38 + W[11][4])
			r38 = (r30 + W[10][4])
			r30 = fma(0.0, r38, r36)
			r29 = (1.0 / r30)
			r30 = fma(0.0, r36, r38)
			r36 = (r30 * r29)
			r29 = (0.0 - W[18][2])
			r30 = fma(r36, W[18][4], r29)
			r36 = (1.0 / r30)
			r30 = (0.0 - W[18][3])
			r29 = fma(r36, r30, (-0.30000001192092896))
			r36 = (r29 * 0.58823529824253595)
			r29 = clamp(r36, 0.0, 1.0)
			K[17] = (r29 <= 0.0)
			if (not K[17]) then
			else
				K[14] = (W[18][2] * 5.0)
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[30] * r7)
			r7 = (K[11] * r8)
			r8 = (0.0 - r6)
			r9 = (K[32] * r8)
			r8 = (K[25] * r5)
			r5 = (K[16] * r6)
			r10 = fma(r7, K[29], r9)
			r9 = (K[15] * r6)
			r11 = (0.0 * r6)
			r6 = fma(r7, K[7], r5)
			r5 = fma(r8, K[8], r10)
			r10 = fma(r7, K[28], r9)
			r9 = fma(0.0, r7, r11)
			r7 = fma(r8, K[10], r6)
			r6 = (0.0 + r5)
			r5 = fma(r8, K[12], r10)
			r10 = (0.0 - r8)
			r8 = fma(0.0, r10, r9)
			r10 = (0.0 + r7)
			r7 = (r6 * K[23])
			r9 = (0.0 + r5)
			r5 = (r6 * K[21])
			r11 = fma(r10, K[31], r7)
			r7 = (r6 * K[22])
			r6 = (r8 + 1.0)
			r8 = fma(r10, K[13], r5)
			r5 = fma(r9, K[26], r11)
			r11 = fma(r10, K[27], r7)
			r7 = fma(r9, K[9], r8)
			r8 = fma(K[18], r6, r5)
			r5 = fma(r9, K[24], r11)
			r9 = fma(K[20], r6, r7)
			r7 = fma(K[19], r6, r5)
			r5 = (r8 * W[9][1])
			r6 = (r8 * W[8][1])
			r11 = (r8 * W[10][1])
			r10 = fma(r9, W[10][2], r11)
			r11 = fma(r9, W[8][2], r6)
			r6 = (r8 * W[11][1])
			r8 = fma(r9, W[9][2], r5)
			r5 = fma(r9, W[11][2], r6)
			r6 = fma(r7, W[10][3], r10)
			r10 = fma(r7, W[8][3], r11)
			r11 = fma(r7, W[9][3], r8)
			r8 = fma(r7, W[11][3], r5)
			r7 = (r8 + W[11][4])
			r8 = (r6 + W[10][4])
			r2 = r7
			r7 = (r11 + W[9][4])
			r1 = r8
			r8 = (r10 + W[8][4])
			r4 = r7
			r3 = r8
			if (not K[17]) then
			else
				r1 = K[14]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

