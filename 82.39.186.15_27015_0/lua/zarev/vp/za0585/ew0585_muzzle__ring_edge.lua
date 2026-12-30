-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_muzzle__ring_edge.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[13] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[11] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[26] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[13] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[15] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[12] = r12
			else
				K[12] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[25] = r12
			else
				K[25] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[15] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = (r4 * 2.0)
			r12 = floor(r6)
			r6 = A.RandomAttr[3]
			r11 = (r9 * 2.0)
			r2 = floor(r11)
			r11 = (r3 + (-0.079999998211860657))
			r5 = (r12 < 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (r6 * 2.0)
			r7 = (r12 > 0.0)
			r12 = (r7 and 1.0 or 0.0)
			r7 = floor(r5)
			r5 = fma(4.0909084628436156, r11, 1.0700000524520874)
			r8 = fma(4.0909084628436156, r11, 1.0700000524520874)
			r14 = fma(4.0909084628436156, r11, 1.0700000524520874)
			r11 = (r2 < 0.0)
			r15 = (r11 and 1.0 or 0.0)
			r11 = (r2 > 0.0)
			r2 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.61000001430511475))
			r16 = (0.0 - r10)
			r10 = (r16 + r12)
			r12 = (r3 + (-0.37000000476837158))
			r16 = (r3 + 0)
			r17 = (r7 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(0.23076932481995577, r11, 1.9099999666213989)
			r19 = (r7 > 0.0)
			r7 = (r19 and 1.0 or 0.0)
			r19 = fma(0.23076932481995577, r11, 1.9099999666213989)
			r20 = fma(0.23076932481995577, r11, 1.9099999666213989)
			r11 = fma(r12, 0.70833312637276946, 1.7400000095367432)
			r21 = fma(r12, 0.70833312637276946, 1.7400000095367432)
			r22 = fma(r12, 0.70833312637276946, 1.7400000095367432)
			r12 = fma(r16, 7.1250008149072714, 0.5)
			r23 = fma(r16, 7.1250008149072714, 0.5)
			r24 = fma(r16, 7.1250008149072714, 0.5)
			r16 = (0.0 - r18)
			r18 = (r16 + r7)
			r16 = (r3 + (-0.18999999761581421))
			r7 = (r4 + r9)
			r25 = (r9 + r6)
			r26 = (r4 + r6)
			r27 = fma(1.2222223326011896, r16, 1.5199999809265137)
			r28 = fma(1.2222223326011896, r16, 1.5199999809265137)
			r29 = fma(1.2222223326011896, r16, 1.5199999809265137)
			r16 = fma(r7, 0.5, (-0.5))
			r7 = (0.0 - r15)
			r15 = (r7 + r2)
			r2 = (r3 >= 0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = fma(r25, 0.5, (-0.5))
			r25 = (r3 >= 0.079999998211860657)
			r30 = (r25 and 1.0 or 0.0)
			r25 = fma(r26, 0.5, (-0.5))
			r26 = (r16 * 0)
			r16 = fma(r7, (-0.5), 0.5)
			r31 = (r2 * 0)
			r2 = fma(r7, (-0.5), 0.5)
			r32 = (r25 * 0)
			r25 = (0.0 - r30)
			r33 = fma(r7, r25, r7)
			r25 = fma(r26, 2.0, 0)
			r26 = fma(r31, 2.0, 0)
			r31 = (r3 >= 0.18999999761581421)
			r34 = (r31 and 1.0 or 0.0)
			r31 = fma(r7, (-0.5), 0.5)
			r7 = fma(r32, 2.0, 0)
			r32 = fma(r12, r33, r2)
			r2 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = (r10 * 0)
			r10 = (r18 * 0)
			r18 = (0.0 - r34)
			r37 = fma(r30, r18, r30)
			r30 = fma(r23, r33, r31)
			r23 = (r3 >= 0.37000000476837158)
			r31 = (r23 and 1.0 or 0.0)
			r23 = fma(r24, r33, r16)
			r24 = (r15 * 0)
			r15 = fma(r5, r37, r32)
			r5 = fma(r8, r37, r30)
			r8 = (0.0 - r31)
			r30 = fma(r34, r8, r34)
			r34 = fma(r14, r37, r23)
			r14 = (r25 * r24)
			r23 = fma(r28, r30, r5)
			r28 = (r3 >= 0.61000001430511475)
			r5 = (r28 and 1.0 or 0.0)
			r28 = fma(r29, r30, r34)
			r29 = fma(r14, (-2.0), r25)
			r14 = (r7 * r36)
			r25 = fma(r27, r30, r15)
			r27 = (r26 * r10)
			r30 = (r24 * r2)
			r24 = (0.0 - r5)
			r15 = fma(r31, r24, r31)
			r24 = (r36 * r35)
			r36 = (r10 * r12)
			r10 = fma(r14, (-2.0), r7)
			r7 = fma(r27, (-2.0), r26)
			r26 = fma(r30, (-2.0), r2)
			r30 = fma(r21, r15, r23)
			r23 = A.ScaleAttr[2]
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = fma(r24, (-2.0), r35)
			r24 = fma(r36, (-2.0), r12)
			r12 = fma(r11, r15, r25)
			r11 = (r4 + (-0.5))
			r4 = (0.0 - r3)
			r25 = fma(r5, r4, r5)
			r5 = (r6 + (-0.5))
			r6 = (r9 + (-0.5))
			r9 = fma(r22, r15, r28)
			r22 = fma(r11, 0, r26)
			r26 = fma(r19, r25, r30)
			r19 = fma(r5, 0, r21)
			r5 = fma(r6, 0, r24)
			r6 = fma(r17, r25, r12)
			r17 = A.ScaleAttr[3]
			r12 = fma(r20, r25, r9)
			r25 = A.ScaleAttr[4]
			r9 = fma(r3, 2, r26)
			r26 = fma(r29, r1, r22)
			r29 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r24 = (r1 + D[2][4])
			r21 = fma(r10, r1, r19)
			r10 = fma(r7, r1, r5)
			r5 = fma(r3, 2, r6)
			r6 = fma(r3, 2, r12)
			r12 = (r9 * r23)
			r9 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r1 = (r24 * r24)
			r7 = cos(r21)
			K[20] = (r12 * D[3][3])
			r12 = cos(r10)
			r19 = (r1 * 0)
			r1 = sin(r21)
			r21 = (r13 * r5)
			r13 = sin(r10)
			r10 = (r6 * r17)
			r17 = cos(r26)
			r6 = sin(r26)
			r26 = (r19 * 0.5)
			r5 = (r26 * (-1))
			r26 = (r19 * 0.5)
			r30 = (r26 * 0)
			K[17] = (r21 * D[3][2])
			r21 = (r19 * 0.5)
			r19 = (r21 * 0)
			r21 = fma(r24, r29, r19)
			K[29] = (r10 * D[3][4])
			K[19] = (r7 * r12)
			K[24] = (0.0 - r1)
			r10 = (r17 * r12)
			r19 = (r6 * r13)
			K[28] = (r7 * r17)
			r29 = fma(r24, r22, r5)
			r5 = (r17 * r13)
			K[7] = fma(r1, r10, r19)
			r17 = (r6 * r12)
			K[9] = (r7 * r13)
			K[10] = (r7 * r6)
			r7 = fma(r21, r25, r9)
			r21 = fma(r29, r25, r23)
			r29 = (0.0 - r17)
			K[27] = fma(r1, r5, r29)
			r29 = (0.0 - r5)
			K[14] = fma(r1, r17, r29)
			r17 = fma(r24, r20, r30)
			K[16] = fma(r1, r19, r10)
			r19 = (r7 * D[4][1])
			r10 = (r7 * D[6][1])
			r1 = fma(r17, r25, r3)
			r25 = (r7 * D[5][1])
			r7 = fma(r21, D[4][2], r19)
			r19 = fma(r21, D[5][2], r25)
			r25 = fma(r1, D[4][3], r7)
			r7 = fma(r21, D[6][2], r10)
			r10 = fma(r1, D[5][3], r19)
			K[23] = (r25 + D[4][4])
			r25 = fma(r1, D[6][3], r7)
			K[22] = (r10 + D[5][4])
			K[21] = (r25 + D[6][4])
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
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[20] * r8)
			r8 = (K[17] * r6)
			r6 = (r5 * K[24])
			r9 = fma(r8, K[19], r6)
			r6 = (K[29] * r7)
			r7 = (r5 * K[28])
			r10 = fma(r8, K[7], r7)
			r7 = fma(K[9], r6, r9)
			r9 = (r5 * K[10])
			r11 = fma(K[27], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[14], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[30])
			r12 = fma(0.0, r8, r7)
			r7 = fma(K[16], r6, r5)
			r5 = fma(r9, K[8], r11)
			r11 = (r10 * K[18])
			r8 = fma(0.0, r6, r12)
			r12 = (0.0 + r7)
			r7 = (r10 * K[13])
			r10 = fma(r9, K[26], r11)
			r11 = fma(r12, K[12], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r9, K[11], r7)
			r9 = fma(r12, K[25], r10)
			r10 = fma(K[23], r5, r11)
			r11 = fma(r12, K[15], r8)
			r8 = fma(K[22], r5, r9)
			r9 = (r10 * W[0][1])
			r12 = (r10 * W[1][1])
			r7 = fma(K[21], r5, r11)
			r11 = (r10 * W[2][1])
			r5 = (r10 * W[9][1])
			r6 = fma(r8, W[0][2], r9)
			r9 = fma(r8, W[1][2], r12)
			r12 = (r10 * W[3][1])
			r13 = fma(r8, W[2][2], r11)
			r11 = fma(r7, W[0][3], r6)
			r6 = fma(r7, W[1][3], r9)
			r9 = fma(r8, W[3][2], r12)
			r12 = fma(r7, W[2][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r6 + W[1][4])
			r6 = fma(r7, W[3][3], r9)
			r9 = (r12 + W[2][4])
			r12 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r6 + W[3][4])
			r6 = (r9 + 0)
			r9 = fma(r11, W[7][2], r12)
			r12 = fma(r11, W[6][2], r14)
			r14 = (r10 * W[11][1])
			r11 = (r10 * W[8][1])
			r10 = fma(r6, W[7][3], r9)
			r9 = fma(r6, W[6][3], r12)
			r12 = fma(r8, W[11][2], r14)
			r14 = fma(r8, W[9][2], r5)
			r5 = fma(r8, W[8][2], r11)
			r8 = fma(r13, W[7][4], r10)
			r10 = fma(r13, W[6][4], r9)
			r9 = (1.0 / r8)
			r8 = fma(r7, W[11][3], r12)
			r12 = fma(r7, W[9][3], r14)
			r14 = fma(r7, W[8][3], r5)
			r5 = (r8 + W[11][4])
			r8 = (r12 + W[9][4])
			r12 = (r14 + W[8][4])
			r14 = (r10 * r9)
			r9 = (r14 * r5)
			r3 = r12
			r2 = r8
			r1 = r9
			r4 = r5
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

