-- oink.industries
-- lua source: lua/zarev/vp/za0452/ew0452_bullet__leaf_center.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			K[22] = r7
			if (not r2) then
				r5 = 0
			end
			K[18] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[26] = r6
			else
				K[26] = 0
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
				K[22] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[18] = r11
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
			r5 = (r4 + r2)
			r10 = (r2 + r11)
			r12 = (r4 + r11)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = (r11 * 2.0)
			r6 = (r7 < 0.0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = floor(r12)
			r12 = (r7 > 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = (r2 * 2.0)
			r14 = floor(r12)
			r12 = (r3 + 0)
			r15 = (r3 + (-0.50999999046325684))
			r16 = (0.0 - r13)
			r13 = (r16 + r7)
			r16 = (r3 >= 0)
			r7 = (r16 and 1.0 or 0.0)
			r16 = fma((-0.38627445251379672), r12, 0.99699997901916504)
			r17 = (r14 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma((-0.38627445251379672), r12, 0.99699997901916504)
			r19 = (r14 > 0.0)
			r14 = (r19 and 1.0 or 0.0)
			r19 = fma((-0.38627445251379672), r12, 0.99699997901916504)
			r12 = fma((-0.85714287452030413), r15, 0.80000001192092896)
			r20 = fma((-0.85714287452030413), r15, 0.80000001192092896)
			r21 = fma((-0.85714287452030413), r15, 0.80000001192092896)
			r15 = (0.0 - r18)
			r18 = (r15 + r14)
			r14 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (r3 >= 0.50999999046325684)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r7, (-0.99699997901916504), 0.99699997901916504)
			r25 = (r6 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(r7, (-0.99699997901916504), 0.99699997901916504)
			r27 = (r6 > 0.0)
			r6 = (r27 and 1.0 or 0.0)
			r27 = fma(r7, (-0.99699997901916504), 0.99699997901916504)
			r28 = (0.0 - r24)
			r29 = fma(r7, r28, r7)
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = (r9 * 0.17453292012214661)
			r9 = (0.0 - r26)
			r26 = (r9 + r6)
			r6 = (r18 * 0)
			r18 = fma(r16, r29, r23)
			r16 = fma(r17, r29, r25)
			r25 = fma(r7, 2.0, 0)
			r7 = (0.0 - r3)
			r17 = fma(r24, r7, r24)
			r7 = (r26 * 0)
			r26 = A.ScaleAttr[2]
			r24 = (r13 * 0)
			r13 = (r5 * 0.34906584024429321)
			r5 = (r10 * 0.17453292012214661)
			r10 = (r25 * r6)
			r23 = fma(r20, r17, r16)
			r16 = (r6 * r14)
			r6 = (r24 * r22)
			r20 = (r7 * r15)
			r9 = fma(r13, 2.0, 0)
			r13 = fma(r5, 2.0, 0)
			r5 = fma(r19, r29, r27)
			r29 = A.ScaleAttr[3]
			r19 = fma(r12, r17, r18)
			r18 = fma(r16, (-2.0), r14)
			r14 = fma(r6, (-2.0), r22)
			r6 = fma(r20, (-2.0), r15)
			r20 = (r13 * r24)
			r24 = (r11 + (-0.5))
			r11 = (r9 * r7)
			r7 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r3, 0.37999999523162842, r19)
			r19 = fma(r10, (-2.0), r25)
			r25 = fma(r20, (-2.0), r13)
			r13 = fma(r24, 6.2831854820251465, r14)
			r24 = fma(r11, (-2.0), r9)
			r9 = fma(r7, 6.2831854820251465, r18)
			r18 = fma(r4, 6.2831854820251465, r6)
			r6 = fma(r21, r17, r5)
			r21 = fma(r3, 0.37999999523162842, r23)
			r23 = (r8 * r2)
			r8 = fma(r25, r1, r13)
			r13 = fma(r19, r1, r9)
			r19 = fma(r24, r1, r18)
			r1 = fma(r3, 0.37999999523162842, r6)
			r3 = (r21 * r26)
			K[14] = (r23 * D[3][2])
			r23 = cos(r8)
			r26 = (r1 * r29)
			r1 = cos(r13)
			r29 = sin(r13)
			K[11] = (r3 * D[3][3])
			r3 = sin(r8)
			r8 = sin(r19)
			r13 = cos(r19)
			K[15] = (r26 * D[3][4])
			r26 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			K[25] = (r23 * r1)
			K[24] = (0.0 - r3)
			r6 = (r8 * r1)
			r18 = (r29 * r8)
			r24 = (r13 * r1)
			K[19] = (r23 * r13)
			K[9] = (r23 * r8)
			r8 = (r29 * r13)
			K[8] = (r23 * r29)
			K[30] = fma(r3, r24, r18)
			K[28] = fma(r3, r18, r24)
			r24 = (0.0 - r6)
			K[13] = fma(r3, r8, r24)
			r24 = (0.0 - r8)
			K[10] = fma(r3, r6, r24)
			r6 = (r26 * D[4][1])
			r24 = (r26 * D[6][1])
			r3 = (r26 * D[5][1])
			r26 = fma(r19, D[4][2], r6)
			r6 = fma(r19, D[6][2], r24)
			r24 = fma(r19, D[5][2], r3)
			r19 = fma(r21, D[4][3], r26)
			r26 = fma(r21, D[5][3], r24)
			K[21] = (r19 + D[4][4])
			r19 = fma(r21, D[6][3], r6)
			K[17] = (r26 + D[5][4])
			K[16] = (r19 + D[6][4])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r8)
			r8 = (K[11] * r5)
			r5 = (K[15] * r7)
			r7 = (r8 * K[24])
			r9 = (r8 * K[25])
			r10 = fma(r6, K[19], r7)
			r7 = (0.0 * r8)
			r11 = (r8 * K[8])
			r8 = fma(r6, K[30], r9)
			r9 = fma(K[9], r5, r10)
			r10 = fma(0.0, r6, r7)
			r7 = fma(r6, K[13], r11)
			r11 = fma(K[10], r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(K[28], r5, r7)
			r7 = (0.0 + r11)
			r11 = (r8 * K[29])
			r6 = (0.0 + r9)
			r9 = fma(0.0, r5, r10)
			r5 = (r8 * K[26])
			r10 = fma(r7, K[23], r11)
			r11 = (r8 * K[27])
			r8 = (r9 + 1.0)
			r9 = fma(r7, K[7], r5)
			r5 = fma(r6, K[20], r10)
			r10 = fma(r7, K[22], r11)
			r7 = fma(r6, K[12], r9)
			r9 = fma(K[21], r8, r5)
			r5 = fma(r6, K[18], r10)
			r10 = fma(K[17], r8, r7)
			r7 = (r9 * W[0][1])
			r6 = fma(K[16], r8, r5)
			r8 = (r9 * W[1][1])
			r5 = (r9 * W[2][1])
			r11 = fma(r10, W[0][2], r7)
			r7 = fma(r10, W[1][2], r8)
			r8 = fma(r10, W[2][2], r5)
			r5 = fma(r6, W[0][3], r11)
			r11 = fma(r6, W[1][3], r7)
			r7 = (r9 * W[3][1])
			r12 = fma(r6, W[2][3], r8)
			r8 = (r5 + W[0][4])
			r5 = (r11 + W[1][4])
			r11 = fma(r10, W[3][2], r7)
			r7 = (r12 + W[2][4])
			r12 = (r8 * W[7][1])
			r13 = (r8 * W[6][1])
			r8 = fma(r6, W[3][3], r11)
			r11 = (r7 + 0)
			r7 = fma(r5, W[7][2], r12)
			r12 = (r8 + W[3][4])
			r8 = fma(r5, W[6][2], r13)
			r5 = (r9 * W[11][1])
			r13 = fma(r11, W[7][3], r7)
			r7 = (r9 * W[9][1])
			r14 = fma(r11, W[6][3], r8)
			r8 = (r9 * W[8][1])
			r9 = fma(r12, W[7][4], r13)
			r13 = fma(r10, W[11][2], r5)
			r5 = (1.0 / r9)
			r9 = fma(r12, W[6][4], r14)
			r14 = fma(r10, W[9][2], r7)
			r7 = fma(r10, W[8][2], r8)
			r10 = fma(r6, W[11][3], r13)
			r13 = (r9 * r5)
			r9 = fma(r6, W[9][3], r14)
			r14 = (r10 + W[11][4])
			r10 = fma(r6, W[8][3], r7)
			r3 = r14
			r7 = (r9 + W[9][4])
			r9 = (r13 * r14)
			r13 = (r10 + W[8][4])
			r4 = r13
			r2 = r7
			r1 = r9
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

