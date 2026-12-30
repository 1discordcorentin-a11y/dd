-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_end__denki.lua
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
			r2 = A.ScaleAttr[1]
			r5 = (D[8][1] * D[8][1])
			r6 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r7 = (D[9][1] * D[9][1])
			r8 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][2], D[9][2], r7)
			r7 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r7)
			r9 = mn(0.0, r4)
			r10 = fma(D[9][3], D[9][3], r5)
			r5 = fma(D[10][3], D[10][3], r8)
			r8 = sqrt(r10)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r5)
			r12 = (r6 > 0.0)
			r6 = (r9 + r2)
			r2 = (r8 > 0.0)
			if r12 then
				r8 = rsq(r7)
				r7 = r8
			else
				r7 = 0
			end
			r8 = (r11 > 0.0)
			r11 = r7
			if (not r12) then
				r11 = 0
			end
			K[7] = r11
			if r2 then
				r7 = rsq(r10)
				r10 = r7
			else
				r10 = 0
			end
			r7 = r10
			if r8 then
				r10 = rsq(r5)
				r5 = r10
			else
				r5 = 0
			end
			r10 = r5
			if r12 then
				r5 = (r11 * D[8][1])
				K[18] = r5
			else
				K[18] = 0
			end
			if r12 then
				r5 = (r11 * D[9][1])
				K[13] = r5
			else
				K[13] = 0
			end
			if r12 then
				r12 = (r11 * D[10][1])
				K[7] = r12
			end
			if (not r2) then
				r7 = 0
			end
			K[26] = r7
			if (not r8) then
				r10 = 0
			end
			K[22] = r10
			if r2 then
				r12 = (r7 * D[8][2])
				K[20] = r12
			else
				K[20] = 0
			end
			if r2 then
				r12 = (r7 * D[9][2])
				K[27] = r12
			else
				K[27] = 0
			end
			if r8 then
				r12 = (r10 * D[8][3])
				K[25] = r12
			else
				K[25] = 0
			end
			if r8 then
				r12 = (r10 * D[9][3])
				K[24] = r12
			else
				K[24] = 0
			end
			if r2 then
				r2 = (r7 * D[10][2])
				K[26] = r2
			end
			if r8 then
				r8 = (r10 * D[10][3])
				K[22] = r8
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r10 = A.RandomAttr[3]
			r2 = (r4 + r8)
			r7 = (r4 * 2.0)
			r12 = floor(r7)
			r7 = (r8 + r10)
			r11 = (r4 + r10)
			r5 = fma(r2, 0.5, (-0.5))
			r2 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r12 < 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (r12 > 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r13 = (r8 * 2.0)
			r14 = floor(r13)
			r13 = fma(r11, 1.3076924840374171, 0.50999999046325684)
			r15 = fma(r11, 0, 1)
			r16 = fma(r11, 1.3076924840374171, 0.50999999046325684)
			r11 = (r10 * 2.0)
			r17 = floor(r11)
			r11 = (0.0 - r9)
			r9 = (r11 + r12)
			r12 = (r3 + (-0.12999999523162842))
			r11 = (r3 + (-0.30000001192092896))
			r18 = (r3 + (-0.60000002384185791))
			r19 = fma(0.94117618184603991, r12, 0.68000000715255737)
			r20 = fma(0, r12, 1)
			r21 = fma(0.94117618184603991, r12, 0.68000000715255737)
			r12 = fma(0.40000000000000002, r11, 0.8399999737739563)
			r22 = (r14 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(0, r11, 1)
			r24 = fma(0.40000000000000002, r11, 0.8399999737739563)
			r11 = fma(0.75000007450581041, r18, 0.95999997854232788)
			r25 = (r14 > 0.0)
			r14 = (r25 and 1.0 or 0.0)
			r25 = fma(0, r18, 1)
			r26 = fma(0.75000007450581041, r18, 0.95999997854232788)
			r18 = (r3 >= 0)
			r27 = (r18 and 1.0 or 0.0)
			r18 = (r17 < 0.0)
			r28 = (r18 and 1.0 or 0.0)
			r18 = (r17 > 0.0)
			r17 = (r18 and 1.0 or 0.0)
			r18 = (r5 * 0)
			r5 = (r3 >= 0.12999999523162842)
			r29 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r23)
			r23 = (r5 + r14)
			r14 = fma(r27, (-0.50999999046325684), 0.50999999046325684)
			r5 = (0.0 - r28)
			r28 = (r5 + r17)
			r17 = fma(r27, (-1), 1)
			r5 = fma(r27, (-0.50999999046325684), 0.50999999046325684)
			r30 = (0.0 - r29)
			r31 = fma(r27, r30, r27)
			r27 = (r7 * 0)
			r7 = fma(r18, 2.0, 0)
			r18 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = (r2 * 0)
			r2 = (r23 * 0)
			r23 = (r3 >= 0.30000001192092896)
			r34 = (r23 and 1.0 or 0.0)
			r23 = fma(r15, r31, r17)
			r15 = fma(r16, r31, r5)
			r5 = fma(r33, 2.0, 0)
			r33 = (r3 >= 0.60000002384185791)
			r16 = (r33 and 1.0 or 0.0)
			r33 = fma(r13, r31, r14)
			r31 = (0.0 - r34)
			r14 = fma(r29, r31, r29)
			r31 = (r28 * 0)
			r28 = (r9 * 0)
			r9 = (0.0 - r16)
			r29 = fma(r34, r9, r34)
			r9 = fma(r20, r14, r23)
			r23 = A.ScaleAttr[2]
			r20 = fma(r21, r14, r15)
			r15 = A.ScaleAttr[3]
			r21 = fma(r19, r14, r33)
			r14 = (r7 * r2)
			r33 = (r5 * r31)
			r19 = fma(r27, 2.0, 0)
			r27 = fma(r24, r29, r20)
			r24 = fma(r12, r29, r21)
			r12 = A.ScaleAttr[4]
			r21 = fma(r14, (-2.0), r7)
			r7 = fma(r33, (-2.0), r5)
			r5 = (r2 * r18)
			r2 = (r1 + D[2][4])
			r33 = (r3 >= 1)
			r3 = (r33 and 1.0 or 0.0)
			r33 = A.LocalVecAttr[1]
			r14 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r34 = fma(r22, r29, r9)
			r22 = (r19 * r28)
			r9 = (r28 * r32)
			r28 = fma(r5, (-2.0), r18)
			r18 = (r2 * r2)
			r5 = (0.0 - r3)
			r29 = fma(r16, r5, r16)
			r16 = (r31 * r30)
			r31 = (r10 + (-0.5))
			r10 = fma(r9, (-2.0), r32)
			r32 = (r4 + (-0.5))
			r4 = (r18 * 0)
			r18 = fma(r22, (-2.0), r19)
			r22 = fma(r11, r29, r24)
			r24 = fma(r25, r29, r34)
			r34 = fma(r26, r29, r27)
			r29 = fma(r32, 0, r28)
			r32 = fma(r16, (-2.0), r30)
			r30 = fma(r31, 0, r10)
			r10 = (r8 + (-0.5))
			r8 = (r4 * 0.5)
			r31 = (r8 * (-1))
			r8 = (r4 * 0.5)
			r16 = (r8 * 0)
			r8 = (r4 * 0.5)
			r4 = (r8 * 0)
			r8 = fma(r10, 0, r32)
			r32 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r27 = fma(r3, 1.2599999904632568, r22)
			r22 = fma(r3, 1, r24)
			r24 = fma(r21, r1, r29)
			r29 = fma(r18, r1, r30)
			r30 = fma(r3, 1.2599999904632568, r34)
			r34 = fma(r7, r1, r8)
			r7 = (r6 * r27)
			r6 = (r22 * r23)
			r23 = fma(r2, r33, r4)
			r4 = sin(r24)
			r33 = cos(r24)
			r24 = (r30 * r15)
			r15 = cos(r29)
			r30 = sin(r29)
			K[29] = (r6 * D[3][3])
			r6 = cos(r34)
			r29 = fma(r2, r20, r16)
			r20 = sin(r34)
			K[30] = (r7 * D[3][2])
			r7 = fma(r2, r14, r31)
			r14 = fma(r23, r12, r32)
			K[10] = (r24 * D[3][4])
			K[8] = (r15 * r4)
			r24 = fma(r29, r12, r28)
			r29 = (r4 * r6)
			r28 = (r4 * r20)
			K[11] = (r15 * r33)
			r4 = (r33 * r6)
			K[15] = (r15 * r6)
			K[14] = (0.0 - r30)
			r6 = (r33 * r20)
			K[17] = (r15 * r20)
			K[16] = fma(r30, r4, r28)
			r20 = (0.0 - r6)
			K[19] = fma(r30, r29, r20)
			r20 = (0.0 - r29)
			K[23] = fma(r30, r6, r20)
			K[28] = fma(r30, r28, r4)
			r30 = fma(r7, r12, r10)
			r12 = (r14 * D[6][1])
			r10 = (r14 * D[5][1])
			r7 = (r14 * D[4][1])
			r14 = fma(r30, D[6][2], r12)
			r12 = fma(r30, D[5][2], r10)
			r10 = fma(r30, D[4][2], r7)
			r30 = fma(r24, D[4][3], r10)
			r10 = fma(r24, D[5][3], r12)
			r12 = fma(r24, D[6][3], r14)
			K[9] = (r30 + D[4][4])
			K[21] = (r10 + D[5][4])
			K[12] = (r12 + D[6][4])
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
			r5 = (K[29] * r8)
			r8 = (K[30] * r6)
			r6 = (0.0 * r5)
			r9 = (r5 * K[14])
			r10 = (r5 * K[11])
			r11 = (K[10] * r7)
			r7 = fma(r8, K[15], r9)
			r9 = (r5 * K[8])
			r5 = fma(r8, K[16], r10)
			r10 = fma(K[17], r11, r7)
			r7 = fma(r8, K[19], r9)
			r9 = fma(K[23], r11, r5)
			r5 = (0.0 + r10)
			r10 = fma(0.0, r8, r6)
			r6 = fma(K[28], r11, r7)
			r7 = (0.0 + r9)
			r9 = (r5 * K[18])
			r8 = (r5 * K[13])
			r12 = fma(r7, K[20], r9)
			r9 = (r5 * K[7])
			r5 = (0.0 + r6)
			r6 = fma(0.0, r11, r10)
			r10 = fma(r7, K[27], r8)
			r8 = fma(r7, K[26], r9)
			r9 = fma(r5, K[25], r12)
			r12 = (r6 + 1.0)
			r6 = fma(r5, K[24], r10)
			r10 = fma(r5, K[22], r8)
			r5 = fma(K[9], r12, r9)
			r9 = fma(K[21], r12, r6)
			r6 = fma(K[12], r12, r10)
			r12 = (r5 * W[10][1])
			r10 = (r5 * W[9][1])
			r8 = (r5 * W[8][1])
			r7 = (r5 * W[11][1])
			r5 = fma(r9, W[10][2], r12)
			r12 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r8)
			r8 = fma(r9, W[11][2], r7)
			r7 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[9][3], r12)
			r12 = fma(r6, W[8][3], r10)
			r10 = fma(r6, W[11][3], r8)
			r6 = (r7 + W[10][4])
			r7 = (r5 + W[9][4])
			r5 = (r12 + W[8][4])
			r12 = (r10 + W[11][4])
			r4 = r5
			r3 = r7
			r1 = r6
			r2 = r12
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

