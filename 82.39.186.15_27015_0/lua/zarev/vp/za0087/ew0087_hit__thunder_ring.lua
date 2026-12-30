-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_hit__thunder_ring.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = A.RandomAttr[1]
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r10 = (r7 > 0.0)
			r7 = sqrt(r9)
			r11 = (r5 > 0.0)
			r5 = mn(0.0, r6)
			r12 = D[10][3]
			if r10 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r7 > 0.0)
			r7 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r7 = 0
			end
			K[17] = r7
			r8 = (r5 + (-0.0))
			r5 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r2 = 0
			end
			K[10] = r2
			if r13 then
				r8 = rsq(r9)
				r12 = r8
			end
			r8 = r12
			if r10 then
				r12 = (r7 * D[8][1])
				K[22] = r12
			else
				K[22] = 0
			end
			if r10 then
				r12 = (r7 * D[9][1])
				K[12] = r12
			else
				K[12] = 0
			end
			if r11 then
				r12 = (r2 * D[8][2])
				r9 = r12
			else
				r9 = 0
			end
			K[30] = r9
			if r11 then
				r9 = (r2 * D[9][2])
				r12 = r9
			else
				r12 = 0
			end
			r9 = (r5 + r4)
			K[18] = r12
			if r10 then
				r10 = (r7 * D[10][1])
				K[17] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[10] = r10
			end
			if (not r11) then
				K[18] = 0
			end
			if (not r11) then
				K[30] = 0
			end
			if (not r13) then
				r8 = 0
			end
			K[21] = r8
			if r13 then
				r11 = (r8 * D[8][3])
				K[26] = r11
			else
				K[26] = 0
			end
			if r13 then
				r11 = (r8 * D[9][3])
				K[25] = r11
			else
				K[25] = 0
			end
			if r13 then
				r13 = (r8 * D[10][3])
				K[21] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[3]
			r8 = (r6 * 2.0)
			r11 = floor(r8)
			r8 = A.RandomAttr[2]
			r10 = (r13 * 2.0)
			r2 = floor(r10)
			r10 = (r3 + 0)
			r7 = (r3 + (-0.5))
			r12 = (r8 * 2.0)
			r4 = floor(r12)
			r12 = (r11 < 0.0)
			r5 = (r12 and 1.0 or 0.0)
			r12 = (r11 > 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = fma(r7, 1.9473687842942389, 0.82999998331069946)
			r14 = (r2 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r5)
			r5 = (r14 + r11)
			r14 = (r4 < 0.0)
			r11 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, 1.1199999451637268, 0.27000001072883606)
			r16 = (r4 > 0.0)
			r4 = (r16 and 1.0 or 0.0)
			r16 = fma(r10, 1.1199999451637268, 0.27000001072883606)
			r17 = fma(r10, 1.1199999451637268, 0.27000001072883606)
			r10 = (r6 + r8)
			r18 = (r6 + r13)
			r19 = fma(r7, 1.9473687842942389, 0.82999998331069946)
			r20 = (0.0 - r11)
			r11 = (r20 + r4)
			r20 = (r8 + r13)
			r4 = (r2 > 0.0)
			r2 = (r4 and 1.0 or 0.0)
			r4 = fma(r10, 0.5, (-0.5))
			r10 = (r3 >= 0)
			r21 = (r10 and 1.0 or 0.0)
			r10 = fma(r18, 0.5, (-0.5))
			r18 = fma(r7, 1.9473687842942389, 0.82999998331069946)
			r7 = fma(r20, 0.5, (-0.5))
			r20 = (0.0 - r15)
			r15 = (r20 + r2)
			r20 = fma(r21, (-0.27000001072883606), 0.27000001072883606)
			r2 = (r4 * 0)
			r4 = (r3 >= 0.5)
			r22 = (r4 and 1.0 or 0.0)
			r4 = (r7 * 0)
			r7 = (r10 * 0)
			r10 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = fma(r21, (-0.27000001072883606), 0.27000001072883606)
			r26 = fma(r21, (-0.27000001072883606), 0.27000001072883606)
			r27 = (0.0 - r22)
			r28 = fma(r21, r27, r21)
			r27 = (r15 * 0)
			r15 = (r3 >= 0.68999999761581421)
			r3 = (r15 and 1.0 or 0.0)
			r15 = fma(r2, 2.0, 0)
			r2 = fma(r16, r28, r25)
			r16 = fma(r14, r28, r26)
			r14 = (0.0 - r3)
			r26 = fma(r22, r14, r22)
			r22 = fma(r4, 2.0, 0)
			r4 = (r11 * 0)
			r11 = (r5 * 0)
			r5 = fma(r17, r28, r20)
			r20 = fma(r12, r26, r2)
			r12 = fma(r19, r26, r16)
			r19 = A.ScaleAttr[2]
			r16 = (r15 * r4)
			r2 = (r22 * r27)
			r28 = (r4 * r10)
			r4 = (r11 * r24)
			r17 = fma(r7, 2.0, 0)
			r7 = (r27 * r23)
			r27 = fma(r16, (-2.0), r15)
			r15 = fma(r2, (-2.0), r22)
			r22 = fma(r18, r26, r5)
			r18 = A.ScaleAttr[3]
			r5 = fma(r28, (-2.0), r10)
			r10 = A.ScaleAttr[4]
			r28 = fma(r4, (-2.0), r24)
			r4 = (r17 * r11)
			r11 = (r6 + (-0.5))
			r6 = (r13 + (-0.5))
			r13 = fma(r7, (-2.0), r23)
			r7 = (r8 + (-0.5))
			r8 = fma(r4, (-2.0), r17)
			r17 = fma(r11, 0, r5)
			r5 = fma(r6, 0, r28)
			r6 = fma(r7, 0, r13)
			r7 = fma(r3, 1.2000000476837158, r12)
			r12 = (r1 + D[2][4])
			r13 = fma(r3, 1.2000000476837158, r20)
			r20 = fma(r3, 1.2000000476837158, r22)
			r3 = fma(r8, r1, r5)
			r8 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r28 = fma(r27, r1, r17)
			r27 = (r7 * r19)
			r19 = fma(r15, r1, r6)
			r15 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r7 = cos(r3)
			K[15] = (r27 * D[3][3])
			r27 = cos(r28)
			r17 = sin(r28)
			r28 = sin(r3)
			r3 = (r9 * r13)
			r13 = cos(r19)
			r9 = sin(r19)
			r19 = (r20 * r18)
			K[11] = (r3 * D[3][2])
			r3 = (r12 * (-0.029146317580716615))
			r20 = exp2(r3)
			r3 = fma((-49.498363421199251), r20, 49.498363421199251)
			r20 = (0.0 - r3)
			r3 = (r12 + r20)
			r20 = (r3 * 50.000047683761295)
			r3 = (r20 * 0)
			r20 = (r3 * 0)
			r18 = (r3 * (-1))
			r11 = (r3 * 0)
			r3 = (r12 * (-0.029146317580716615))
			r12 = exp2(r3)
			r3 = fma(r12, (-50.000047683761295), 50.000047683761295)
			K[16] = (r7 * r27)
			r12 = (r17 * r9)
			r4 = (r27 * r13)
			K[14] = (r19 * D[3][4])
			K[13] = (r7 * r13)
			r19 = fma(r3, r8, r20)
			K[29] = (0.0 - r28)
			r8 = (r17 * r13)
			K[24] = fma(r28, r4, r12)
			r13 = (r27 * r9)
			r27 = fma(r3, r5, r18)
			K[7] = (r7 * r9)
			r9 = (0.0 - r8)
			K[8] = fma(r28, r13, r9)
			K[27] = (r7 * r17)
			r17 = fma(r19, r10, r15)
			r19 = (0.0 - r13)
			K[28] = fma(r28, r8, r19)
			r19 = fma(r3, r22, r11)
			r11 = fma(r27, r10, r1)
			K[9] = fma(r28, r12, r4)
			r28 = (r17 * D[4][1])
			r12 = (r17 * D[6][1])
			r4 = fma(r19, r10, r6)
			r10 = (r17 * D[5][1])
			r17 = fma(r11, D[4][2], r28)
			r28 = fma(r11, D[6][2], r12)
			r12 = fma(r11, D[5][2], r10)
			r10 = fma(r4, D[4][3], r17)
			r17 = fma(r4, D[5][3], r12)
			K[23] = (r10 + D[4][4])
			r10 = fma(r4, D[6][3], r28)
			K[20] = (r17 + D[5][4])
			K[19] = (r10 + D[6][4])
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
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[15] * r8)
			r8 = (K[11] * r6)
			r6 = (r5 * K[29])
			r9 = (r5 * K[16])
			r10 = (K[14] * r7)
			r7 = fma(r8, K[13], r6)
			r6 = fma(r8, K[24], r9)
			r9 = fma(K[7], r10, r7)
			r7 = fma(K[8], r10, r6)
			r6 = (r5 * K[27])
			r11 = (0.0 + r9)
			r9 = (0.0 * r5)
			r5 = (0.0 + r7)
			r7 = fma(r8, K[28], r6)
			r6 = (r11 * K[22])
			r12 = fma(0.0, r8, r9)
			r9 = fma(K[9], r10, r7)
			r7 = fma(r5, K[30], r6)
			r6 = (r11 * K[12])
			r8 = (0.0 + r9)
			r9 = fma(0.0, r10, r12)
			r12 = (r11 * K[17])
			r11 = fma(r5, K[18], r6)
			r6 = fma(r8, K[26], r7)
			r7 = (r9 + 1.0)
			r9 = fma(r5, K[10], r12)
			r12 = fma(r8, K[25], r11)
			r11 = fma(K[23], r7, r6)
			r6 = fma(r8, K[21], r9)
			r9 = fma(K[20], r7, r12)
			r12 = (r11 * W[0][1])
			r8 = (r11 * W[1][1])
			r5 = fma(K[19], r7, r6)
			r7 = (r11 * W[2][1])
			r6 = (r11 * W[9][1])
			r10 = fma(r9, W[0][2], r12)
			r12 = fma(r9, W[1][2], r8)
			r8 = (r11 * W[3][1])
			r13 = fma(r9, W[2][2], r7)
			r7 = fma(r9, W[9][2], r6)
			r6 = fma(r5, W[0][3], r10)
			r10 = fma(r5, W[1][3], r12)
			r12 = fma(r9, W[3][2], r8)
			r8 = fma(r5, W[2][3], r13)
			r13 = fma(r5, W[9][3], r7)
			r7 = (r6 + W[0][4])
			r6 = (r10 + W[1][4])
			r10 = fma(r5, W[3][3], r12)
			r12 = (r8 + W[2][4])
			r8 = (r7 * W[7][1])
			r14 = (r7 * W[6][1])
			r7 = (r10 + W[3][4])
			r10 = (r12 + 0.075000002980232239)
			r12 = fma(r6, W[7][2], r8)
			r8 = fma(r6, W[6][2], r14)
			r6 = (r11 * W[11][1])
			r14 = (r11 * W[8][1])
			r11 = fma(r10, W[7][3], r12)
			r12 = fma(r10, W[6][3], r8)
			r10 = fma(r9, W[11][2], r6)
			r6 = fma(r9, W[8][2], r14)
			r9 = fma(r7, W[7][4], r11)
			r11 = fma(r7, W[6][4], r12)
			r12 = (1.0 / r9)
			r9 = fma(r5, W[11][3], r10)
			r10 = fma(r5, W[8][3], r6)
			r5 = (r13 + W[9][4])
			r13 = (r9 + W[11][4])
			r9 = (r10 + W[8][4])
			r10 = (r11 * r12)
			r12 = (r10 * r13)
			r2 = r9
			r4 = r5
			r1 = r12
			r3 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

