-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_end__denki.lua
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
			K[9] = r5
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
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[21] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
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
				K[9] = r11
			end
			if (not r2) then
				K[21] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r4 * 2.0)
			r10 = floor(r7)
			r7 = (r2 + r11)
			r12 = (r4 + r11)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r12, 0.5, (-0.5))
			r12 = (r10 < 0.0)
			r6 = (r12 and 1.0 or 0.0)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r13 = fma(r12, 1.3076924840374171, 0.50999999046325684)
			r14 = fma(r12, 0, 1)
			r15 = fma(r12, 1.3076924840374171, 0.50999999046325684)
			r12 = (r11 * 2.0)
			r16 = (r3 + (-0.12999999523162842))
			r17 = floor(r12)
			r12 = (0.0 - r6)
			r6 = (r12 + r10)
			r12 = (r2 * 2.0)
			r10 = floor(r12)
			r12 = (r3 + (-0.30000001192092896))
			r18 = (r3 + (-0.60000002384185791))
			r19 = fma(0.94117618184603991, r16, 0.68000000715255737)
			r20 = fma(0, r16, 1)
			r21 = fma(0.94117618184603991, r16, 0.68000000715255737)
			r16 = fma(r12, 0.40000000000000002, 0.8399999737739563)
			r22 = fma(r12, 0, 1)
			r23 = fma(r12, 0.40000000000000002, 0.8399999737739563)
			r12 = fma(r18, 0.10000005960464833, 0.95999997854232788)
			r24 = fma(r18, 0, 1)
			r25 = fma(r18, 0.10000005960464833, 0.95999997854232788)
			r18 = (r10 < 0.0)
			r26 = (r18 and 1.0 or 0.0)
			r18 = (r10 > 0.0)
			r10 = (r18 and 1.0 or 0.0)
			r18 = (r17 < 0.0)
			r27 = (r18 and 1.0 or 0.0)
			r18 = (r17 > 0.0)
			r17 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0)
			r28 = (r18 and 1.0 or 0.0)
			r18 = (r9 * 0)
			r9 = (r3 >= 0.12999999523162842)
			r29 = (r9 and 1.0 or 0.0)
			r9 = (r1 * (-0.32192807338953117))
			r30 = (0.0 - r26)
			r26 = (r30 + r10)
			r30 = (0.0 - r27)
			r27 = (r30 + r17)
			r17 = fma(r28, (-0.50999999046325684), 0.50999999046325684)
			r30 = fma(r28, (-0.50999999046325684), 0.50999999046325684)
			r10 = fma(r28, (-1), 1)
			r31 = (0.0 - r29)
			r32 = fma(r28, r31, r28)
			r28 = (r7 * 0)
			r7 = fma(r18, 2.0, 0)
			r18 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = (r5 * 0.034906584769487381)
			r5 = (r26 * 0)
			r26 = exp2(r9)
			r9 = (r3 >= 0.30000001192092896)
			r35 = (r9 and 1.0 or 0.0)
			r9 = fma(r15, r32, r30)
			r15 = (r3 >= 0.60000002384185791)
			r30 = (r15 and 1.0 or 0.0)
			r15 = fma(r13, r32, r17)
			r13 = fma(r14, r32, r10)
			r14 = (0.0 - r35)
			r32 = fma(r29, r14, r29)
			r14 = fma(r34, 2.0, 0.052359879016876221)
			r34 = (r27 * 0)
			r27 = fma(r28, 2.0, 0)
			r28 = fma(r26, (-5.0000002980232416), 5.0000002980232416)
			r26 = (r6 * 0)
			r6 = (0.0 - r30)
			r29 = fma(r35, r6, r35)
			r6 = fma(r21, r32, r9)
			r21 = A.ScaleAttr[3]
			r9 = (r7 * r5)
			r35 = fma(r19, r32, r15)
			r15 = fma(r20, r32, r13)
			r32 = A.ScaleAttr[2]
			r13 = (r5 * r18)
			r5 = fma(r23, r29, r6)
			r23 = fma(r9, (-2.0), r7)
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = fma(r16, r29, r35)
			r16 = A.ScaleAttr[4]
			r35 = fma(r22, r29, r15)
			r22 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r9 = (r1 + D[2][4])
			r1 = (r14 * r34)
			r6 = (r27 * r26)
			r20 = (r34 * r31)
			r34 = (r26 * r33)
			r26 = fma(r13, (-2.0), r18)
			r18 = (r9 * r9)
			r13 = fma(r1, (-2.0), r14)
			r14 = (0.0 - r3)
			r1 = fma(r30, r14, r30)
			r30 = fma(r20, (-2.0), r31)
			r20 = fma(r34, (-2.0), r33)
			r34 = (r11 + (-0.5))
			r11 = (r18 * 0)
			r18 = (r4 + (-0.5))
			r4 = fma(r6, (-2.0), r27)
			r6 = fma(r12, r1, r7)
			r7 = fma(r24, r1, r35)
			r35 = fma(r34, 0, r20)
			r20 = (r11 * 0.5)
			r34 = (r20 * (-1))
			r20 = (r11 * 0.5)
			r24 = (r20 * 0)
			r20 = fma(r25, r1, r5)
			r5 = fma(r18, 0, r26)
			r26 = (r2 + (-0.5))
			r2 = (r11 * 0.5)
			r11 = (r2 * 0)
			r2 = fma(r26, 6.2831854820251465, r30)
			r26 = fma(r3, 1, r6)
			r6 = fma(r3, 1, r7)
			r7 = fma(r4, r28, r35)
			r35 = fma(r23, r28, r5)
			r23 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r30 = fma(r3, 1, r20)
			r20 = fma(r13, r28, r2)
			r28 = (r8 * r26)
			r8 = (r6 * r32)
			r6 = fma(r9, r22, r11)
			r11 = sin(r7)
			r22 = (r30 * r21)
			r21 = cos(r35)
			r30 = sin(r35)
			K[24] = (r28 * D[3][2])
			r28 = cos(r7)
			K[20] = (r8 * D[3][3])
			r8 = sin(r20)
			r7 = fma(r9, r15, r34)
			r15 = cos(r20)
			r20 = fma(r9, r29, r24)
			K[8] = (r22 * D[3][4])
			r22 = fma(r6, r16, r23)
			K[10] = (r28 * r21)
			r23 = (r30 * r8)
			r6 = (r21 * r15)
			K[15] = (r28 * r15)
			K[14] = (0.0 - r11)
			r24 = (r21 * r8)
			r21 = (r30 * r15)
			K[17] = fma(r11, r6, r23)
			K[16] = (r28 * r8)
			K[19] = (r28 * r30)
			r30 = (0.0 - r24)
			K[18] = fma(r11, r21, r30)
			r30 = fma(r20, r16, r4)
			r4 = (0.0 - r21)
			K[26] = fma(r11, r24, r4)
			K[28] = fma(r11, r23, r6)
			r11 = fma(r7, r16, r5)
			r5 = (r22 * D[6][1])
			r7 = (r22 * D[4][1])
			r16 = fma(r11, D[6][2], r5)
			r5 = (r22 * D[5][1])
			r22 = fma(r11, D[4][2], r7)
			r7 = fma(r11, D[5][2], r5)
			r11 = fma(r30, D[4][3], r22)
			r22 = fma(r30, D[5][3], r7)
			r7 = fma(r30, D[6][3], r16)
			K[12] = (r11 + D[4][4])
			K[25] = (r22 + D[5][4])
			K[22] = (r7 + D[6][4])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[24] * r6)
			r6 = (K[20] * r8)
			r8 = (K[8] * r7)
			r7 = (r6 * K[14])
			r9 = (r6 * K[10])
			r10 = fma(r5, K[15], r7)
			r7 = fma(r5, K[17], r9)
			r9 = fma(K[16], r8, r10)
			r10 = (r6 * K[19])
			r11 = (0.0 * r6)
			r6 = fma(K[26], r8, r7)
			r7 = (0.0 + r9)
			r9 = fma(r5, K[18], r10)
			r10 = fma(0.0, r5, r11)
			r5 = (0.0 + r6)
			r6 = (r7 * K[30])
			r11 = (r7 * K[29])
			r12 = fma(K[28], r8, r9)
			r9 = fma(r5, K[7], r6)
			r6 = (r7 * K[27])
			r7 = fma(r5, K[23], r11)
			r11 = (0.0 + r12)
			r12 = fma(0.0, r8, r10)
			r10 = fma(r5, K[11], r6)
			r5 = fma(r11, K[21], r7)
			r7 = (r12 + 1.0)
			r12 = fma(r11, K[13], r9)
			r9 = fma(r11, K[9], r10)
			r11 = fma(K[12], r7, r5)
			r5 = fma(K[25], r7, r12)
			r12 = fma(K[22], r7, r9)
			r9 = (r11 * W[9][1])
			r7 = (r11 * W[8][1])
			r10 = (r11 * W[10][1])
			r6 = (r11 * W[11][1])
			r11 = fma(r5, W[9][2], r9)
			r9 = fma(r5, W[8][2], r7)
			r7 = fma(r5, W[10][2], r10)
			r10 = fma(r5, W[11][2], r6)
			r6 = fma(r12, W[9][3], r11)
			r11 = fma(r12, W[8][3], r9)
			r9 = fma(r12, W[10][3], r7)
			r7 = fma(r12, W[11][3], r10)
			r12 = (r6 + W[9][4])
			r6 = (r11 + W[8][4])
			r11 = (r9 + W[10][4])
			r9 = (r7 + W[11][4])
			r2 = r6
			r4 = r12
			r1 = r11
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

