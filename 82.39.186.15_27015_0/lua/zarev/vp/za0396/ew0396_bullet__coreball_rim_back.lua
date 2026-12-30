-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_bullet__coreball_rim_back.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r4 = A.ScaleAttr[1]
			r5 = (r2 * 0)
			r6 = fma(r3, 0.125, r5)
			r5 = (D[8][1] * D[8][1])
			r3 = fma(D[8][2], D[8][2], r5)
			r5 = (D[9][1] * D[9][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[8][3], D[8][3], r3)
			r3 = fma(D[9][2], D[9][2], r5)
			r5 = sqrt(r8)
			r9 = (r6 * 6.28318548)
			r10 = fma(D[10][2], D[10][2], r7)
			r7 = cos(r9)
			r9 = fma(D[9][3], D[9][3], r3)
			r3 = floor(r6)
			r11 = sqrt(r9)
			r12 = (r5 > 0.0)
			r5 = fma(D[10][3], D[10][3], r10)
			r10 = sqrt(r5)
			r13 = fma(r7, 0.5, 0.5)
			r7 = (0.0 - r3)
			r3 = (r6 + r7)
			r6 = r8
			r7 = r9
			r14 = r5
			r15 = r4
			if r12 then
				r16 = rsq(r8)
				r6 = r16
			end
			r16 = (r11 > 0.0)
			r11 = fma(r13, (-0.10000000149011612), 1.0)
			r13 = (r10 > 0.0)
			r10 = (r3 >= 0.5)
			r8 = (r10 and 1.0 or 0.0)
			if r16 then
				r10 = rsq(r9)
				r7 = r10
			end
			if r13 then
				r10 = rsq(r5)
				r14 = r10
			end
			r10 = fma(r3, (-0.10000000149011612), 1.0)
			r3 = fma(r8, (-0.10000000149011612), 0.10000000149011612)
			r8 = (r11 * 1)
			r11 = mn(0.0, r2)
			if r12 then
				r5 = (r6 * D[9][1])
				r9 = r5
			else
				r9 = 1
			end
			r5 = abs(r10)
			r10 = (r5 + (-0.0))
			r5 = (0.0 - r3)
			r3 = (r5 + 1.0)
			r5 = (r11 + (-0.0))
			r11 = clamp(r5, 0.0, 1.0)
			r5 = r10
			K[18] = r9
			if r16 then
				r9 = (r7 * D[9][2])
				r17 = r9
			else
				r17 = 1
			end
			K[22] = r17
			if r16 then
				r17 = (r7 * D[10][2])
				r9 = r17
			else
				r9 = 0.10000000149011612
			end
			K[12] = r9
			if r13 then
				r9 = (r14 * D[8][3])
				r17 = r9
			else
				r17 = 0
			end
			r9 = fma(0, r10, r8)
			r8 = abs(r3)
			r3 = (r8 + (-0.0))
			r8 = (r11 + r4)
			K[10] = r17
			if r12 then
				r17 = (r6 * D[8][1])
				r5 = r17
			end
			K[19] = r5
			if r12 then
				r5 = (r6 * D[10][1])
				r6 = r5
			else
				r6 = 0
			end
			K[23] = r6
			if r16 then
				r6 = (r7 * D[8][2])
				r15 = r6
			end
			K[7] = r15
			if r13 then
				r15 = (r14 * D[9][3])
				r6 = r15
			else
				r6 = 0
			end
			r15 = fma(0, r3, r9)
			K[13] = r6
			if r13 then
				r6 = (r14 * D[10][3])
				r14 = r6
			else
				r14 = 0
			end
			K[21] = r14
			if (not r12) then
				K[23] = 0
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r16) then
				K[12] = 0
			end
			if (not r16) then
				K[22] = 0
			end
			if (not r16) then
				K[7] = 0
			end
			if (not r13) then
				K[21] = 0
			end
			if (not r13) then
				K[13] = 0
			end
			if (not r13) then
				K[10] = 0
			end
			r13 = (r2 * 0)
			r16 = fma(r13, 15, r1)
			r13 = (r16 * 0.066666666666666666)
			r16 = floor(r13)
			r12 = (0.0 - r16)
			r16 = (r13 + r12)
			r12 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r14 = (r2 + r12)
			r6 = (r12 + r13)
			r3 = (r2 + r13)
			r9 = fma(r14, 0.5, (-0.5))
			r14 = fma(r6, 0.5, (-0.5))
			r6 = fma(r3, 0.5, (-0.5))
			r3 = (r2 * 2.0)
			r7 = floor(r3)
			r3 = (r7 < 0.0)
			r5 = (r3 and 1.0 or 0.0)
			r3 = (r7 > 0.0)
			r7 = (r3 and 1.0 or 0.0)
			r3 = (r12 * 2.0)
			r17 = floor(r3)
			r3 = (r13 * 2.0)
			r4 = floor(r3)
			r3 = (r16 + 0)
			r11 = fma(r3, 0, 1)
			r10 = fma(r3, (-1.4117647471312418), 1)
			r18 = fma(r3, 0.2352942413937249, 0.8399999737739563)
			r3 = (r16 + (-0.17000000178813934))
			r19 = (r16 + (-0.40000000596046448))
			r20 = (r16 + (-0.62000000476837158))
			r21 = (0.0 - r5)
			r5 = (r21 + r7)
			r21 = fma(0, r3, 1)
			r7 = fma((-0.39130422670133841), r3, 0.75999999046325684)
			r22 = fma(0.52173914170220104, r3, 0.87999999523162842)
			r3 = fma(0, r19, 1)
			r23 = (r17 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(0.40909079209832055, r19, 0.67000001668930054)
			r25 = fma(0, r19, 1)
			r19 = fma(r20, 0, 1)
			r26 = (r17 > 0.0)
			r17 = (r26 and 1.0 or 0.0)
			r26 = fma(r20, 0.90909098298097502, 0.75999999046325684)
			r27 = fma(r20, (-0.86363647447146252), 1)
			r20 = (r16 + (-0.8399999737739563))
			r28 = (r4 < 0.0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = (r9 * 0)
			r9 = (r4 > 0.0)
			r4 = (r9 and 1.0 or 0.0)
			r9 = (r14 * 0)
			r14 = (r6 * 0)
			r6 = (r5 * 0)
			r5 = (0.0 - r24)
			r24 = (r5 + r17)
			r17 = (r16 >= 0)
			r5 = (r17 and 1.0 or 0.0)
			r17 = (r16 >= 0.17000000178813934)
			r30 = (r17 and 1.0 or 0.0)
			r17 = fma(0, r20, 1)
			r31 = fma(0.2500000931322422, r20, 0.95999997854232788)
			r32 = fma(0.18749979045245505, r20, 0.81000000238418579)
			r20 = (0.0 - r29)
			r29 = (r20 + r4)
			r20 = fma(r28, 2.0, 0)
			r28 = fma(r9, 2.0, 0)
			r9 = fma(r14, 2.0, 0)
			r14 = A.InitRotateAttr[1]
			r4 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = fma(r5, (-1), 1)
			r35 = fma(r5, (-1), 1)
			r36 = fma(r5, (-0.8399999737739563), 0.8399999737739563)
			r37 = (0.0 - r30)
			r38 = fma(r5, r37, r5)
			r37 = (r16 >= 0.40000000596046448)
			r5 = (r37 and 1.0 or 0.0)
			r37 = (r24 * 0)
			r24 = (r9 * r6)
			r39 = fma(r18, r38, r36)
			r18 = fma(r11, r38, r34)
			r34 = fma(r10, r38, r35)
			r38 = (0.0 - r5)
			r10 = fma(r30, r38, r30)
			r30 = (r16 >= 0.62000000476837158)
			r38 = (r30 and 1.0 or 0.0)
			r30 = (r29 * 0)
			r29 = fma(r22, r10, r39)
			r39 = fma(r7, r10, r34)
			r34 = fma(r21, r10, r18)
			r10 = (r6 * r33)
			r6 = (0.0 - r38)
			r18 = fma(r5, r6, r5)
			r6 = fma(r24, (-2.0), r9)
			r9 = fma(r10, (-2.0), r33)
			r33 = (r20 * r37)
			r10 = fma(r23, r18, r39)
			r39 = fma(r3, r18, r34)
			r34 = fma(r25, r18, r29)
			r29 = fma(r33, (-2.0), r20)
			r33 = (r28 * r30)
			r20 = (r37 * r14)
			r37 = fma(r33, (-2.0), r28)
			r33 = fma(r20, (-2.0), r14)
			r20 = (r30 * r4)
			r30 = A.ScaleAttr[4]
			r14 = (r1 + D[2][4])
			r28 = fma(r20, (-2.0), r4)
			r4 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r18 = (r16 >= 0.8399999737739563)
			r3 = (r18 and 1.0 or 0.0)
			r18 = (r13 + (-0.5))
			r13 = (r14 * r14)
			r23 = (0.0 - r3)
			r24 = fma(r38, r23, r38)
			r23 = (r13 * 0)
			r13 = fma(r18, 0, r9)
			r9 = fma(r26, r24, r10)
			r10 = fma(r27, r24, r34)
			r27 = (r23 * 0.5)
			r34 = (r27 * 0)
			r27 = (r23 * 0.5)
			r26 = (r27 * (-1))
			r27 = fma(r19, r24, r39)
			r19 = (r23 * 0.5)
			r23 = (r19 * 0)
			r19 = (r16 >= 1)
			r16 = (r19 and 1.0 or 0.0)
			r19 = (r12 + (-0.5))
			r12 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r39 = A.LocalPosAttr[3]
			r18 = (r2 + (-0.5))
			r2 = A.ScaleAttr[2]
			r38 = (0.0 - r16)
			r5 = fma(r3, r38, r3)
			r38 = fma(r18, 0, r33)
			r18 = A.ScaleAttr[3]
			r33 = fma(r6, r1, r13)
			r6 = fma(r19, 0, r28)
			r19 = fma(r14, r4, r23)
			r23 = fma(r29, r1, r38)
			r29 = fma(r37, r1, r6)
			r6 = fma(r17, r5, r27)
			r27 = fma(r32, r5, r10)
			r32 = fma(r31, r5, r9)
			r31 = fma(r14, r20, r34)
			r34 = fma(r14, r25, r26)
			r26 = fma(r19, r30, r12)
			r12 = fma(r16, 1, r6)
			r6 = fma(r16, 0.8399999737739563, r27)
			r27 = fma(r16, 1, r32)
			r16 = fma(r31, r30, r24)
			r31 = (r26 * D[5][1])
			r24 = (r8 * r12)
			r8 = sin(r23)
			r12 = cos(r23)
			r23 = cos(r29)
			r32 = sin(r29)
			r29 = (r6 * r18)
			r6 = (r27 * r2)
			r27 = (r26 * D[6][1])
			r2 = cos(r33)
			r18 = fma(r16, D[5][2], r31)
			K[26] = sin(r33)
			r33 = (r26 * D[4][1])
			r26 = (r15 * r24)
			r24 = (r15 * r29)
			r29 = (r15 * r6)
			r6 = fma(r16, D[6][2], r27)
			r27 = fma(r34, r30, r39)
			r39 = fma(r16, D[4][2], r33)
			r33 = (r12 * r23)
			r16 = (r8 * r32)
			K[32] = (r24 * D[3][4])
			r24 = (r12 * r32)
			K[31] = (r2 * r12)
			r12 = (r8 * r23)
			K[30] = (r2 * r8)
			K[28] = (r2 * r23)
			r23 = (r2 * r32)
			K[29] = fma(K[26], r33, r16)
			r2 = fma(K[26], r16, r33)
			K[27] = (r26 * D[3][2])
			r26 = fma(r27, D[6][3], r6)
			r6 = fma(r27, D[5][3], r18)
			r18 = fma(r27, D[4][3], r39)
			K[25] = (r29 * D[3][3])
			r29 = (0.0 - r24)
			K[24] = fma(K[26], r12, r29)
			r29 = (0.0 - r12)
			r12 = fma(K[26], r24, r29)
			K[17] = (r18 + D[4][4])
			K[15] = (r6 + D[5][4])
			K[14] = (r26 + D[6][4])
			r26 = (K[17] * W[11][1])
			r6 = (K[17] * W[10][1])
			K[11] = (0.0 - r23)
			r23 = fma(K[15], W[11][2], r26)
			r26 = fma(K[15], W[10][2], r6)
			r6 = fma(K[14], W[11][3], r23)
			r23 = fma(K[14], W[10][3], r26)
			K[9] = (0.0 - r2)
			K[8] = (0.0 - r12)
			r12 = (r6 + W[11][4])
			r6 = (r23 + W[10][4])
			r23 = fma(0.0, r6, r12)
			r2 = (1.0 / r23)
			r23 = fma(0.0, r12, r6)
			r12 = (r23 * r2)
			r2 = (0.0 - W[18][2])
			r23 = fma(r12, W[18][4], r2)
			r12 = (1.0 / r23)
			r23 = (0.0 - W[18][3])
			r2 = fma(r12, r23, (-0.30000001192092896))
			r12 = (r2 * 0.58823529824253595)
			r2 = clamp(r12, 0.0, 1.0)
			K[20] = (r2 <= 0.0)
			if (not K[20]) then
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[32] * r7)
			r7 = (K[27] * r6)
			r6 = (r5 * K[30])
			r9 = (0.0 - r5)
			r10 = (K[26] * r9)
			r9 = (r5 * K[31])
			r11 = (0.0 * r5)
			r5 = fma(r7, K[24], r6)
			r6 = fma(K[28], r7, r10)
			r10 = (K[25] * r8)
			r8 = fma(r7, K[29], r9)
			r9 = fma(0.0, r7, r11)
			r7 = fma(r10, K[11], r6)
			r6 = (0.0 + r7)
			r7 = fma(r10, K[9], r5)
			r5 = fma(r10, K[8], r8)
			r8 = (0.0 - r10)
			r10 = fma(0.0, r8, r9)
			r9 = (r6 * K[23])
			r8 = (r6 * K[18])
			r11 = (r6 * K[19])
			r6 = (0.0 + r5)
			r5 = (0.0 + r7)
			r7 = fma(r6, K[12], r9)
			r9 = fma(r6, K[22], r8)
			r8 = fma(r6, K[7], r11)
			r11 = fma(r5, K[21], r7)
			r7 = (r10 + 1.0)
			r10 = fma(r5, K[10], r8)
			r8 = fma(K[14], r7, r11)
			r11 = fma(r5, K[13], r9)
			r5 = fma(K[17], r7, r10)
			r10 = fma(K[15], r7, r11)
			r7 = (r5 * W[11][1])
			r11 = (r5 * W[10][1])
			r9 = (r5 * W[9][1])
			r6 = (r5 * W[8][1])
			r5 = fma(r10, W[11][2], r7)
			r7 = fma(r10, W[10][2], r11)
			r11 = fma(r10, W[9][2], r9)
			r9 = fma(r10, W[8][2], r6)
			r10 = fma(r8, W[11][3], r5)
			r5 = fma(r8, W[10][3], r7)
			r7 = fma(r8, W[9][3], r11)
			r11 = fma(r8, W[8][3], r9)
			r9 = (r10 + W[11][4])
			r10 = (r5 + W[10][4])
			r5 = (r7 + W[9][4])
			r7 = (r11 + W[8][4])
			r3 = r7
			r4 = r5
			r1 = r10
			r2 = r9
			if (not K[20]) then
			else
				r1 = K[16]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

