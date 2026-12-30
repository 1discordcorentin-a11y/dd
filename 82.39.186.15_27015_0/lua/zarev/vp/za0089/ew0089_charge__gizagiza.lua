-- oink.industries
-- lua source: lua/zarev/vp/za0089/ew0089_charge__gizagiza.lua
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
			K[25] = r7
			if (not r2) then
				r5 = 0
			end
			K[21] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[19] = r6
			else
				K[19] = 0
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
			K[26] = r9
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
				K[25] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[21] = r11
			end
			if (not r2) then
				K[26] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[3]
			r11 = A.RandomAttr[2]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r2 * 2.0)
			r10 = floor(r5)
			r5 = (r7 < 0.0)
			r12 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.33000001311302185))
			r9 = (r3 + 0)
			r6 = (r3 >= 0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = fma(0.48837206884614065, r5, 0.55000001192092896)
			r14 = fma(1, r5, 0.33000001311302185)
			r15 = fma(0.48837206884614065, r5, 0.55000001192092896)
			r5 = (r7 > 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = (r11 * 2.0)
			r16 = (r3 >= 0.33000001311302185)
			r17 = (r16 and 1.0 or 0.0)
			r16 = floor(r5)
			r5 = fma(r9, 0.21212127232792163, 0.47999998927116394)
			r18 = fma(r9, 0.51515154525486995, 0.15999999642372131)
			r19 = fma(r9, 0.21212127232792163, 0.47999998927116394)
			r9 = fma(r13, (-0.15999999642372131), 0.15999999642372131)
			r20 = fma(r13, (-0.47999998927116394), 0.47999998927116394)
			r21 = fma(r13, (-0.47999998927116394), 0.47999998927116394)
			r22 = (0.0 - r12)
			r12 = (r22 + r7)
			r22 = (r3 + (-0.75999999046325684))
			r7 = (r10 < 0.0)
			r23 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r17)
			r24 = fma(r13, r7, r13)
			r13 = (r10 > 0.0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = (r16 < 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = fma(1, r22, 0.75999999046325684)
			r25 = fma(1, r22, 0.75999999046325684)
			r26 = fma(1, r22, 0.75999999046325684)
			r22 = (0.0 - r23)
			r23 = (r22 + r10)
			r22 = fma(r5, r24, r21)
			r21 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r10 = A.InitRotateAttr[3]
			r27 = (r16 > 0.0)
			r16 = (r27 and 1.0 or 0.0)
			r27 = (r4 + r11)
			r28 = (r11 + r2)
			r29 = (r4 + r2)
			r30 = (r3 >= 0.75999999046325684)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r7)
			r7 = (r30 + r16)
			r30 = fma(r27, 0.5, (-0.5))
			r27 = fma(r28, 0.5, (-0.5))
			r28 = fma(r29, 0.5, (-0.5))
			r29 = (r30 * 0)
			r30 = (r27 * 0)
			r27 = (r28 * 0)
			r28 = (r12 * 0)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r31)
			r16 = fma(r17, r12, r17)
			r17 = fma(r29, 2.0, 0)
			r29 = fma(r30, 2.0, 0)
			r30 = fma(r27, 2.0, 0)
			r27 = fma(r18, r24, r9)
			r9 = fma(r19, r24, r20)
			r24 = (0.0 - r3)
			r20 = fma(r31, r24, r31)
			r31 = (r28 * r10)
			r24 = (r7 * 0)
			r7 = (r23 * 0)
			r23 = fma(r6, r16, r22)
			r6 = fma(r14, r16, r27)
			r27 = fma(r15, r16, r9)
			r16 = fma(r31, (-2.0), r10)
			r10 = A.ScaleAttr[3]
			r31 = (r24 * r21)
			r15 = (r7 * r5)
			r9 = (r2 + (-0.5))
			r2 = fma(r26, r20, r27)
			r27 = fma(r13, r20, r23)
			r23 = fma(r25, r20, r6)
			r6 = fma(r31, (-2.0), r21)
			r21 = fma(r15, (-2.0), r5)
			r5 = (r30 * r28)
			r28 = fma(r9, 0, r16)
			r9 = (r17 * r24)
			r24 = (r4 + (-0.5))
			r4 = (r11 + (-0.5))
			r11 = fma(r5, (-2.0), r30)
			r5 = (r29 * r7)
			r7 = fma(r9, (-2.0), r17)
			r17 = fma(r24, 0, r6)
			r24 = A.ScaleAttr[4]
			r6 = fma(r4, 6.2831854820251465, r21)
			r21 = A.ScaleAttr[2]
			r4 = fma(r5, (-2.0), r29)
			r29 = fma(r11, r1, r28)
			r28 = fma(r7, r1, r17)
			r17 = fma(r3, 1, r2)
			r2 = fma(r3, 1, r27)
			r27 = fma(r3, 1, r23)
			r3 = fma(r4, r1, r6)
			r6 = (r17 * r10)
			r17 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r4 = A.LocalVecAttr[3]
			r23 = sin(r29)
			r7 = (r1 + D[2][4])
			r1 = cos(r29)
			r29 = sin(r28)
			r11 = (r8 * r2)
			r8 = cos(r28)
			r28 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			K[9] = (r6 * D[3][4])
			K[10] = sin(r3)
			r6 = cos(r3)
			K[28] = (r11 * D[3][2])
			r11 = (r27 * r21)
			r27 = (r1 * r29)
			r21 = (r23 * r8)
			r3 = (r23 * r29)
			r9 = (r8 * r1)
			r30 = (0.0 - r21)
			K[13] = fma(K[10], r27, r30)
			r30 = ((-0.014499555797527194) * r7)
			r16 = exp2(r30)
			r30 = fma((-99.499256401085219), r16, 99.499256401085219)
			r16 = (0.0 - r30)
			r30 = (r16 + r7)
			r16 = (r30 * 100.00009536752259)
			r30 = (r16 * 0)
			r16 = (r30 * 0)
			r15 = (r30 * (-1))
			r31 = (r30 * 0)
			r30 = ((-0.014499555797527194) * r7)
			r7 = exp2(r30)
			r30 = fma(r7, (-100.00009536752259), 100.00009536752259)
			K[11] = fma(K[10], r3, r9)
			K[15] = (r11 * D[3][3])
			K[16] = (r6 * r1)
			K[17] = (r6 * r23)
			r23 = fma(r30, r17, r16)
			r16 = fma(K[10], r9, r3)
			K[22] = (r6 * r29)
			r29 = (0.0 - r27)
			r27 = fma(K[10], r21, r29)
			r21 = fma(r30, r10, r15)
			r15 = fma(r23, r24, r28)
			K[20] = (0.0 - r16)
			r16 = fma(r30, r4, r31)
			K[8] = (0.0 - r27)
			r27 = (r6 * r8)
			r6 = fma(r21, r24, r2)
			r21 = (r15 * D[4][1])
			r2 = (r15 * D[6][1])
			r8 = (r15 * D[5][1])
			r15 = fma(r16, r24, r5)
			K[14] = (0.0 - r27)
			r27 = fma(r6, D[4][2], r21)
			r21 = fma(r6, D[5][2], r8)
			r8 = fma(r15, D[4][3], r27)
			r27 = fma(r6, D[6][2], r2)
			r6 = fma(r15, D[5][3], r21)
			K[24] = (r8 + D[4][4])
			r8 = fma(r15, D[6][3], r27)
			K[30] = (r6 + D[5][4])
			K[18] = (r8 + D[6][4])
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[9] * r7)
			r7 = (K[28] * r8)
			r8 = (r6 * K[13])
			r9 = (r6 * K[11])
			r10 = (K[15] * r5)
			r5 = fma(r7, K[16], r8)
			r8 = fma(r7, K[17], r9)
			r9 = fma(r10, K[20], r5)
			r5 = (r6 * K[22])
			r11 = fma(r10, K[8], r8)
			r8 = (0.0 + r9)
			r9 = (0.0 * r6)
			r6 = (0.0 - r7)
			r12 = fma(K[10], r6, r5)
			r5 = (0.0 + r11)
			r11 = (r8 * K[29])
			r6 = fma(0.0, r7, r9)
			r9 = fma(r10, K[14], r12)
			r12 = (r8 * K[19])
			r7 = fma(r5, K[23], r11)
			r11 = (0.0 - r10)
			r10 = fma(0.0, r11, r6)
			r6 = (0.0 + r9)
			r9 = (r8 * K[27])
			r8 = fma(r5, K[7], r12)
			r12 = fma(r6, K[26], r7)
			r7 = (r10 + 1.0)
			r10 = fma(r5, K[25], r9)
			r5 = fma(r6, K[12], r8)
			r8 = fma(K[24], r7, r12)
			r12 = fma(r6, K[21], r10)
			r6 = fma(K[30], r7, r5)
			r5 = (r8 * W[0][1])
			r10 = (r8 * W[1][1])
			r9 = fma(K[18], r7, r12)
			r7 = (r8 * W[2][1])
			r12 = fma(r6, W[0][2], r5)
			r5 = fma(r6, W[1][2], r10)
			r10 = (r8 * W[3][1])
			r11 = (r8 * W[9][1])
			r13 = (r8 * W[8][1])
			r14 = fma(r6, W[2][2], r7)
			r7 = fma(r9, W[0][3], r12)
			r12 = fma(r9, W[1][3], r5)
			r5 = fma(r6, W[3][2], r10)
			r10 = fma(r6, W[9][2], r11)
			r11 = fma(r9, W[2][3], r14)
			r14 = (r7 + W[0][4])
			r7 = (r12 + W[1][4])
			r12 = fma(r9, W[3][3], r5)
			r5 = fma(r9, W[9][3], r10)
			r10 = (r11 + W[2][4])
			r11 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r12 + W[3][4])
			r12 = (r5 + W[9][4])
			r5 = (r10 + 0)
			r4 = r12
			r12 = fma(r7, W[7][2], r11)
			r11 = fma(r7, W[6][2], r15)
			r15 = (r8 * W[11][1])
			r8 = fma(r5, W[7][3], r12)
			r12 = fma(r5, W[6][3], r11)
			r11 = fma(r6, W[11][2], r15)
			r15 = fma(r6, W[8][2], r13)
			r13 = fma(r14, W[7][4], r8)
			r8 = fma(r14, W[6][4], r12)
			r14 = (1.0 / r13)
			r13 = fma(r9, W[11][3], r11)
			r11 = fma(r9, W[8][3], r15)
			r9 = (r13 + W[11][4])
			r13 = (r11 + W[8][4])
			r2 = r9
			r11 = (r8 * r14)
			r3 = r13
			r13 = (r11 * r9)
			r1 = r13
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

