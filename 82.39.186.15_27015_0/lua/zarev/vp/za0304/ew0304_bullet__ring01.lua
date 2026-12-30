-- oink.industries
-- lua source: lua/zarev/vp/za0304/ew0304_bullet__ring01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			K[29] = r12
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
			K[30] = r7
			if (not r2) then
				r5 = 0
			end
			K[23] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[31] = r6
			else
				K[31] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[25] = r6
			else
				K[25] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[32] = r6
			else
				K[32] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[22] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[28] = r9
			else
				K[28] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[29] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[30] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[23] = r11
			end
			if (not r2) then
				K[22] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = (r4 * 2.0)
			r9 = floor(r12)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r2 * 2.0)
			r6 = floor(r10)
			r10 = (r11 * 2.0)
			r13 = floor(r10)
			r10 = (r3 + 0)
			r14 = (r9 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r12 * 0)
			r12 = (r3 + (-0.11999999731779099))
			r16 = fma(r10, 1.9166663717478447, 0.60000002384185791)
			r17 = fma(r10, 1.9166663717478447, 0.60000002384185791)
			r18 = fma(r10, 1.9166663717478447, 0.60000002384185791)
			r10 = (r6 < 0.0)
			r19 = (r10 and 1.0 or 0.0)
			r10 = (r6 > 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r13 < 0.0)
			r20 = (r10 and 1.0 or 0.0)
			r10 = (r13 > 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = fma(r12, 0.47619055390627701, 0.82999998331069946)
			r21 = fma(r12, 0.47619055390627701, 0.82999998331069946)
			r22 = fma(r12, 0.47619055390627701, 0.82999998331069946)
			r12 = (0.0 - r19)
			r19 = (r12 + r6)
			r6 = (0.0 - r20)
			r20 = (r6 + r13)
			r13 = (r9 > 0.0)
			r9 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.33000001311302185))
			r6 = (r3 >= 0)
			r12 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r15)
			r15 = (r6 + r9)
			r6 = fma(r12, (-0.60000002384185791), 0.60000002384185791)
			r9 = (r5 * 0)
			r5 = (r3 >= 0.11999999731779099)
			r23 = (r5 and 1.0 or 0.0)
			r5 = (r7 * 0)
			r7 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = fma(0.10447760330964137, r13, 0.93000000715255737)
			r27 = fma(0.10447760330964137, r13, 0.93000000715255737)
			r28 = fma(0.10447760330964137, r13, 0.93000000715255737)
			r13 = fma(r12, (-0.60000002384185791), 0.60000002384185791)
			r29 = (0.0 - r23)
			r30 = fma(r12, r29, r12)
			r29 = (r3 >= 0.33000001311302185)
			r31 = (r29 and 1.0 or 0.0)
			r29 = fma(r12, (-0.60000002384185791), 0.60000002384185791)
			r12 = fma(r14, 2.0, 0)
			r14 = fma(r9, 2.0, 0)
			r9 = fma(r5, 2.0, 0)
			r5 = fma(r16, r30, r13)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r31)
			r13 = fma(r23, r16, r23)
			r23 = A.ScaleAttr[2]
			r16 = fma(r18, r30, r6)
			r6 = fma(r17, r30, r29)
			r30 = (r20 * 0)
			r20 = (r15 * 0)
			r15 = (0.0 - r3)
			r29 = fma(r31, r15, r31)
			r15 = A.ScaleAttr[4]
			r31 = fma(r10, r13, r5)
			r10 = (r19 * 0)
			r19 = fma(r21, r13, r6)
			r21 = fma(r26, r29, r31)
			r31 = (r20 * r25)
			r26 = (r12 * r10)
			r6 = fma(r22, r13, r16)
			r22 = A.ScaleAttr[3]
			r16 = fma(r27, r29, r19)
			r19 = (r10 * r7)
			r10 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r5 = fma(r31, (-2.0), r25)
			r25 = fma(r26, (-2.0), r12)
			r26 = (r14 * r30)
			r12 = fma(r28, r29, r6)
			r6 = A.LocalVecAttr[1]
			r29 = A.LocalVecAttr[2]
			r28 = A.LocalVecAttr[3]
			r31 = (r1 + D[2][4])
			r17 = (r9 * r20)
			r20 = (r30 * r24)
			r30 = (r11 + (-0.5))
			r11 = fma(r26, (-2.0), r14)
			r14 = fma(r19, (-2.0), r7)
			r19 = fma(r17, (-2.0), r9)
			r9 = fma(r20, (-2.0), r24)
			r20 = fma(r30, 6.2831854820251465, r5)
			r30 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r3, 1, r21)
			r21 = fma(r3, 1, r16)
			r16 = fma(r3, 1, r12)
			r3 = fma(r30, 0, r14)
			r14 = fma(r4, 0, r9)
			r4 = fma(r19, r1, r20)
			r19 = ((-0.074000599547213899) * r31)
			r20 = exp2(r19)
			r19 = fma((-19.495720694526682), r20, 19.495720694526682)
			r20 = (0.0 - r19)
			r19 = (r20 + r31)
			r20 = (r19 * 19.999995231629555)
			r19 = (r20 * 0)
			r20 = (r19 * 0)
			r9 = (r19 * (-1))
			r30 = (r19 * 0)
			r19 = ((-0.074000599547213899) * r31)
			r31 = exp2(r19)
			r19 = fma(r31, (-19.999995231629555), 19.999995231629555)
			r31 = fma(r25, r1, r3)
			r3 = fma(r11, r1, r14)
			r11 = (r21 * r23)
			r21 = (r8 * r2)
			r2 = cos(r4)
			r8 = fma(r19, r6, r20)
			r6 = sin(r4)
			r4 = cos(r31)
			K[9] = (r11 * D[3][3])
			r11 = sin(r31)
			r31 = fma(r19, r29, r9)
			r9 = cos(r3)
			r29 = (r16 * r22)
			r22 = sin(r3)
			K[12] = (r21 * D[3][2])
			r21 = fma(r19, r28, r30)
			r19 = fma(r8, r15, r10)
			r8 = fma(r31, r15, r27)
			K[10] = (r29 * D[3][4])
			r29 = fma(r21, r15, r13)
			K[16] = (r2 * r4)
			K[17] = (0.0 - r6)
			r15 = (r4 * r9)
			r21 = (r11 * r22)
			K[14] = (r2 * r9)
			r13 = (r11 * r9)
			K[24] = (r2 * r11)
			r11 = (r4 * r22)
			K[19] = (r2 * r22)
			K[20] = fma(r6, r15, r21)
			r22 = (0.0 - r13)
			K[7] = fma(r6, r11, r22)
			r22 = (0.0 - r11)
			K[27] = fma(r6, r13, r22)
			r13 = (r19 * D[4][1])
			K[11] = fma(r6, r21, r15)
			r21 = (r19 * D[6][1])
			r15 = (r19 * D[5][1])
			r19 = fma(r8, D[4][2], r13)
			r13 = fma(r8, D[5][2], r15)
			r15 = fma(r8, D[6][2], r21)
			r21 = fma(r29, D[4][3], r19)
			r19 = fma(r29, D[5][3], r13)
			K[26] = (r21 + D[4][4])
			r21 = fma(r29, D[6][3], r15)
			K[21] = (r19 + D[5][4])
			r19 = (K[26] * W[11][1])
			r15 = (K[26] * W[10][1])
			K[18] = (r21 + D[6][4])
			r21 = fma(K[21], W[11][2], r19)
			r19 = fma(K[21], W[10][2], r15)
			r15 = fma(K[18], W[11][3], r21)
			r21 = fma(K[18], W[10][3], r19)
			r19 = (r15 + W[11][4])
			r15 = (r21 + W[10][4])
			r21 = fma(0.0, r15, r19)
			r29 = (1.0 / r21)
			r21 = fma(0.0, r19, r15)
			r15 = (r21 * r29)
			r29 = (0.0 - W[18][2])
			r21 = fma(r15, W[18][4], r29)
			r15 = (1.0 / r21)
			r21 = (0.0 - W[18][3])
			r29 = fma(r15, r21, (-1))
			r15 = (r29 * 0.33333333333333331)
			r29 = clamp(r15, 0.0, 1.0)
			K[15] = (r29 <= 0.0)
			if (not K[15]) then
			else
				K[13] = (W[18][2] * 5.0)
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r5)
			r5 = (K[12] * r8)
			r8 = (r6 * K[17])
			r9 = (r6 * K[16])
			r10 = (K[10] * r7)
			r7 = fma(r5, K[14], r8)
			r8 = (r6 * K[24])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[20], r9)
			r9 = fma(K[19], r10, r7)
			r7 = fma(r5, K[27], r8)
			r8 = fma(K[7], r10, r6)
			r6 = (0.0 + r9)
			r9 = fma(0.0, r5, r11)
			r11 = fma(K[11], r10, r7)
			r7 = (0.0 + r8)
			r8 = (r6 * K[31])
			r5 = fma(0.0, r10, r9)
			r9 = (r6 * K[8])
			r10 = fma(r7, K[25], r8)
			r8 = (0.0 + r11)
			r11 = (r6 * K[29])
			r6 = fma(r7, K[32], r9)
			r9 = (r5 + 1.0)
			r5 = fma(r8, K[22], r10)
			r10 = fma(r7, K[30], r11)
			r7 = fma(r8, K[28], r6)
			r6 = fma(K[26], r9, r5)
			r5 = fma(r8, K[23], r10)
			r8 = fma(K[21], r9, r7)
			r7 = (r6 * W[9][1])
			r10 = (r6 * W[8][1])
			r11 = fma(K[18], r9, r5)
			r9 = (r6 * W[10][1])
			r5 = fma(r8, W[9][2], r7)
			r7 = fma(r8, W[8][2], r10)
			r10 = fma(r8, W[10][2], r9)
			r9 = fma(r11, W[9][3], r5)
			r5 = (r6 * W[11][1])
			r6 = fma(r11, W[8][3], r7)
			r7 = (r9 + W[9][4])
			r9 = fma(r11, W[10][3], r10)
			r10 = fma(r8, W[11][2], r5)
			r5 = (r6 + W[8][4])
			r6 = (r9 + W[10][4])
			r9 = fma(r11, W[11][3], r10)
			r11 = (r9 + W[11][4])
			r3 = r5
			r2 = r7
			r1 = r6
			r4 = r11
			if (not K[15]) then
			else
				r1 = K[13]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

