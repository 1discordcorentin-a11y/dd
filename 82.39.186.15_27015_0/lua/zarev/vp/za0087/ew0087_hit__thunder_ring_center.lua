-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_hit__thunder_ring_center.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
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
			K[30] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[16] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[15] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[30] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[24] = r2
			if (not r12) then
				K[24] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r12) then
				K[16] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[17] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[29] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[17] = r2
			end
			if (not r9) then
				K[29] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 * 2.0)
			r12 = floor(r13)
			r13 = (r4 + r9)
			r11 = (r9 + r2)
			r8 = (r4 + r2)
			r5 = fma(r13, 0.5, (-0.5))
			r13 = fma(r11, 0.5, (-0.5))
			r11 = fma(r8, 0.5, (-0.5))
			r8 = (r9 * 2.0)
			r10 = floor(r8)
			r8 = (r12 < 0.0)
			r7 = (r8 and 1.0 or 0.0)
			r8 = (r3 + 0)
			r6 = (r12 > 0.0)
			r12 = (r6 and 1.0 or 0.0)
			r6 = (r2 * 2.0)
			r15 = floor(r6)
			r6 = (0.0 - r7)
			r7 = (r6 + r12)
			r6 = fma(r8, 1.1199999451637268, 0.27000001072883606)
			r12 = fma(r8, 1.1199999451637268, 0.27000001072883606)
			r16 = (r3 >= 0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(r8, 1.1199999451637268, 0.27000001072883606)
			r8 = (r3 >= 0.5)
			r18 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.5))
			r19 = (r15 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(r17, (-0.27000001072883606), 0.27000001072883606)
			r21 = (r15 > 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r18)
			r22 = fma(r17, r21, r17)
			r21 = (r10 < 0.0)
			r23 = (r21 and 1.0 or 0.0)
			r21 = fma(r17, (-0.27000001072883606), 0.27000001072883606)
			r24 = (r10 > 0.0)
			r10 = (r24 and 1.0 or 0.0)
			r24 = fma(r8, 1.9473687842942389, 0.82999998331069946)
			r25 = fma(r8, 1.9473687842942389, 0.82999998331069946)
			r26 = fma(r8, 1.9473687842942389, 0.82999998331069946)
			r8 = fma(r6, r22, r19)
			r19 = (0.0 - r23)
			r23 = (r19 + r10)
			r10 = fma(r12, r22, r21)
			r21 = (r3 >= 0.68999999761581421)
			r3 = (r21 and 1.0 or 0.0)
			r21 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r6 = fma(r17, (-0.27000001072883606), 0.27000001072883606)
			r17 = (0.0 - r20)
			r20 = (r17 + r15)
			r15 = (r5 * 0)
			r5 = (r11 * 0)
			r11 = fma(r16, r22, r6)
			r16 = A.ScaleAttr[3]
			r22 = (0.0 - r3)
			r6 = fma(r18, r22, r18)
			r18 = (r7 * 0)
			r7 = fma(r15, 2.0, 0)
			r15 = fma(r5, 2.0, 0)
			r5 = (r23 * 0)
			r23 = (r13 * 0)
			r13 = (r20 * 0)
			r20 = fma(r24, r6, r8)
			r24 = fma(r25, r6, r10)
			r10 = (r7 * r5)
			r25 = (r15 * r18)
			r8 = (r5 * r21)
			r5 = fma(r26, r6, r11)
			r6 = A.ScaleAttr[2]
			r11 = (r18 * r19)
			r18 = fma(r23, 2.0, 0)
			r23 = fma(r3, 1.2000000476837158, r20)
			r20 = fma(r3, 1.2000000476837158, r24)
			r24 = A.ScaleAttr[4]
			r26 = fma(r8, (-2.0), r21)
			r8 = fma(r3, 1.2000000476837158, r5)
			r5 = fma(r11, (-2.0), r19)
			r19 = (r13 * r12)
			r11 = fma(r10, (-2.0), r7)
			r10 = fma(r25, (-2.0), r15)
			r25 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r3 = (r1 + D[2][4])
			r21 = (r18 * r13)
			r13 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r27 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r19, (-2.0), r12)
			r19 = (r9 + (-0.5))
			r9 = fma(r21, (-2.0), r18)
			r18 = fma(r27, 0, r26)
			r26 = fma(r4, 0, r5)
			r4 = (r14 * r23)
			r14 = fma(r19, 0, r2)
			r2 = (r8 * r16)
			r16 = fma(r11, r1, r18)
			r11 = fma(r10, r1, r26)
			r10 = (r20 * r6)
			r6 = fma(r9, r1, r14)
			r14 = (r3 * (-0.029146317580716615))
			r1 = exp2(r14)
			r14 = fma((-49.498363421199251), r1, 49.498363421199251)
			r1 = (0.0 - r14)
			r14 = (r3 + r1)
			r1 = (r14 * 50.000047683761295)
			r14 = (r1 * 0)
			r1 = (r14 * 0)
			r9 = (r14 * (-1))
			r20 = (r14 * 0)
			r14 = (r3 * (-0.029146317580716615))
			r3 = exp2(r14)
			r14 = fma(r3, (-50.000047683761295), 50.000047683761295)
			r3 = cos(r16)
			r26 = fma(r14, r25, r1)
			r25 = sin(r16)
			K[14] = (r10 * D[3][3])
			r10 = cos(r11)
			K[10] = (r4 * D[3][2])
			r4 = sin(r6)
			r16 = fma(r14, r15, r9)
			r9 = cos(r6)
			r6 = fma(r14, r7, r20)
			r14 = sin(r11)
			K[19] = (r2 * D[3][4])
			r2 = fma(r26, r24, r13)
			r13 = fma(r16, r24, r22)
			r22 = fma(r6, r24, r17)
			K[25] = (r10 * r3)
			r17 = (r25 * r4)
			r6 = (r3 * r9)
			K[20] = (r10 * r9)
			K[21] = (0.0 - r14)
			r24 = (r25 * r9)
			r9 = (r3 * r4)
			K[8] = fma(r14, r6, r17)
			K[27] = (r10 * r25)
			K[26] = (r10 * r4)
			K[28] = fma(r14, r17, r6)
			r17 = (0.0 - r24)
			K[12] = fma(r14, r9, r17)
			r17 = (0.0 - r9)
			K[9] = fma(r14, r24, r17)
			r14 = (r2 * D[6][1])
			r17 = (r2 * D[4][1])
			r24 = (r2 * D[5][1])
			r2 = fma(r13, D[4][2], r17)
			r17 = fma(r13, D[5][2], r24)
			r24 = fma(r22, D[4][3], r2)
			r2 = fma(r13, D[6][2], r14)
			r13 = fma(r22, D[5][3], r17)
			K[23] = (r24 + D[4][4])
			r24 = fma(r22, D[6][3], r2)
			K[13] = (r13 + D[5][4])
			K[11] = (r24 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r5)
			r5 = (K[10] * r8)
			r8 = (K[19] * r7)
			r7 = (r6 * K[21])
			r9 = (r6 * K[25])
			r10 = fma(r5, K[20], r7)
			r7 = fma(r5, K[8], r9)
			r9 = (r6 * K[27])
			r11 = fma(K[26], r8, r10)
			r10 = (0.0 * r6)
			r6 = fma(K[12], r8, r7)
			r7 = fma(r5, K[9], r9)
			r9 = (0.0 + r11)
			r11 = fma(0.0, r5, r10)
			r5 = (0.0 + r6)
			r6 = fma(K[28], r8, r7)
			r7 = (r9 * K[22])
			r10 = fma(0.0, r8, r11)
			r8 = (r9 * K[18])
			r11 = (0.0 + r6)
			r6 = fma(r5, K[16], r7)
			r7 = fma(r5, K[15], r8)
			r8 = (r9 * K[30])
			r9 = fma(r11, K[29], r6)
			r6 = (r10 + 1.0)
			r10 = fma(r5, K[24], r8)
			r8 = fma(r11, K[7], r7)
			r7 = fma(K[23], r6, r9)
			r9 = fma(r11, K[17], r10)
			r11 = fma(K[13], r6, r8)
			r8 = (r7 * W[0][1])
			r10 = fma(K[11], r6, r9)
			r6 = (r7 * W[1][1])
			r9 = (r7 * W[2][1])
			r5 = fma(r11, W[0][2], r8)
			r8 = fma(r11, W[1][2], r6)
			r6 = fma(r11, W[2][2], r9)
			r9 = fma(r10, W[0][3], r5)
			r5 = (r7 * W[3][1])
			r12 = fma(r10, W[1][3], r8)
			r8 = fma(r10, W[2][3], r6)
			r6 = (r9 + W[0][4])
			r9 = fma(r11, W[3][2], r5)
			r5 = (r12 + W[1][4])
			r12 = (r8 + W[2][4])
			r8 = (r6 * W[7][1])
			r13 = fma(r10, W[3][3], r9)
			r9 = (r6 * W[6][1])
			r6 = (r12 + 0.075000002980232239)
			r12 = fma(r5, W[7][2], r8)
			r8 = (r13 + W[3][4])
			r13 = fma(r5, W[6][2], r9)
			r9 = (r7 * W[11][1])
			r5 = fma(r6, W[7][3], r12)
			r12 = (r7 * W[9][1])
			r14 = (r7 * W[8][1])
			r7 = fma(r6, W[6][3], r13)
			r13 = fma(r11, W[11][2], r9)
			r9 = fma(r8, W[7][4], r5)
			r5 = fma(r11, W[9][2], r12)
			r12 = (1.0 / r9)
			r9 = fma(r11, W[8][2], r14)
			r11 = fma(r8, W[6][4], r7)
			r7 = fma(r10, W[11][3], r13)
			r13 = fma(r10, W[9][3], r5)
			r5 = fma(r10, W[8][3], r9)
			r9 = (r7 + W[11][4])
			r7 = (r13 + W[9][4])
			r13 = (r11 * r12)
			r12 = (r5 + W[8][4])
			r5 = (r13 * r9)
			r2 = r12
			r4 = r7
			r1 = r5
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

