-- oink.industries
-- lua source: lua/zarev/vp/za0405/ew0405_bullet__ring_l_start.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			K[11] = r5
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
				K[25] = r10
			else
				K[25] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[12] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[24] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[11] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[20] = r2
			if (not r12) then
				K[20] = 0
			end
			if (not r12) then
				K[24] = 0
			end
			if (not r12) then
				K[12] = 0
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
			K[9] = r2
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
				K[9] = 0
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
			r8 = (r2 * 2.0)
			r10 = floor(r8)
			r8 = (r12 > 0.0)
			r7 = (r8 and 1.0 or 0.0)
			r8 = (r12 < 0.0)
			r12 = (r8 and 1.0 or 0.0)
			r8 = (r9 * 2.0)
			r6 = floor(r8)
			r8 = (0.0 - r12)
			r12 = (r8 + r7)
			r8 = (r3 + (-0.36000001430511475))
			r7 = (r5 * 0)
			r5 = fma(r8, 0.40000057220458984, 2.0699999332427979)
			r15 = fma(r8, 0.40000057220458984, 2.0699999332427979)
			r16 = fma(r8, 0.40000057220458984, 2.0699999332427979)
			r8 = (r3 + 0)
			r17 = (r10 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r10 > 0.0)
			r10 = (r17 and 1.0 or 0.0)
			r17 = (r3 + (-0.61000001430511475))
			r19 = (r6 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r6 > 0.0)
			r6 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r18)
			r18 = (r19 + r10)
			r19 = (r1 * (-0.029146317580716615))
			r10 = (r13 * 0)
			r13 = (r11 * 0)
			r11 = (r3 >= 0)
			r21 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r20)
			r20 = (r11 + r6)
			r11 = (r3 >= 0.36000001430511475)
			r6 = (r11 and 1.0 or 0.0)
			r11 = fma(r7, 2.0, 0)
			r7 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r24 = fma(r8, 0.61111083516369258, 1.8500000238418579)
			r25 = exp2(r19)
			r19 = fma(r8, 0.61111083516369258, 1.8500000238418579)
			r26 = fma(r8, 0.61111083516369258, 1.8500000238418579)
			r8 = fma(r21, (-1.8500000238418579), 1.8500000238418579)
			r27 = (0.0 - r6)
			r28 = fma(r21, r27, r21)
			r27 = fma(r21, (-1.8500000238418579), 1.8500000238418579)
			r29 = (r3 >= 0.61000001430511475)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(0.17948701489841076, r17, 2.1700000762939453)
			r31 = fma(0.17948701489841076, r17, 2.1700000762939453)
			r32 = fma(0.17948701489841076, r17, 2.1700000762939453)
			r17 = fma(r10, 2.0, 0)
			r10 = fma(r13, 2.0, 0)
			r13 = fma(r24, r28, r8)
			r24 = (0.0 - r30)
			r8 = fma(r6, r24, r6)
			r24 = fma(r19, r28, r27)
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			r19 = fma(r21, (-1.8500000238418579), 1.8500000238418579)
			r21 = (r20 * 0)
			r20 = fma(r5, r8, r13)
			r13 = fma(r15, r8, r24)
			r24 = (0.0 - r3)
			r15 = fma(r30, r24, r30)
			r24 = (r18 * 0)
			r18 = fma(r26, r28, r19)
			r26 = A.ScaleAttr[2]
			r28 = fma(r25, (-50.000047683761295), 50.000047683761295)
			r25 = (r12 * 0)
			r12 = A.ScaleAttr[4]
			r19 = fma(r31, r15, r13)
			r31 = A.ScaleAttr[3]
			r13 = (r11 * r21)
			r30 = fma(r16, r8, r18)
			r18 = (r21 * r7)
			r21 = (r17 * r24)
			r8 = fma(r29, r15, r20)
			r20 = fma(r13, (-2.0), r11)
			r13 = fma(r32, r15, r30)
			r32 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r11 = fma(r18, (-2.0), r7)
			r18 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r16 = (r25 * r23)
			r5 = (r1 + D[2][4])
			r1 = fma(r21, (-2.0), r17)
			r17 = (r10 * r25)
			r25 = (r24 * r22)
			r24 = (r4 + (-0.5))
			r4 = fma(r16, (-2.0), r23)
			r23 = (r2 + (-0.5))
			r2 = (r5 * r5)
			r16 = fma(r17, (-2.0), r10)
			r10 = fma(r25, (-2.0), r22)
			r22 = fma(r24, 6.2831854820251465, r11)
			r24 = (r9 + (-0.5))
			r9 = fma(r23, 0.34906584024429321, r4)
			r4 = (r2 * 0)
			r2 = fma(r3, 2.2400000095367432, r8)
			r8 = fma(r3, 2.2400000095367432, r19)
			r19 = fma(r3, 2.2400000095367432, r13)
			r3 = fma(r24, 0.34906584024429321, r10)
			r24 = fma(r20, r28, r22)
			r20 = fma(r16, r28, r9)
			r9 = (r4 * 0.5)
			r16 = (r9 * 1)
			r9 = (r4 * 0.5)
			r22 = (r9 * 0)
			r9 = (r4 * 0.5)
			r4 = (r9 * 0)
			r9 = fma(r1, r28, r3)
			r3 = sin(r24)
			r1 = cos(r24)
			r24 = (r8 * r26)
			r26 = cos(r20)
			r8 = fma(r5, r32, r4)
			r4 = sin(r20)
			r20 = fma(r5, r15, r22)
			r22 = fma(r5, r30, r16)
			r16 = (r14 * r2)
			K[28] = sin(r9)
			K[29] = (r24 * D[3][3])
			r24 = cos(r9)
			r9 = (r19 * r31)
			r19 = fma(r8, r12, r18)
			r18 = fma(r22, r12, r7)
			r7 = fma(r20, r12, r29)
			K[8] = (r16 * D[3][2])
			r16 = (r3 * r26)
			r29 = (r4 * r1)
			r12 = (r3 * r4)
			r20 = (r1 * r26)
			K[16] = (r9 * D[3][4])
			r9 = (0.0 - r29)
			K[27] = fma(K[28], r16, r9)
			K[13] = (r26 * r24)
			K[21] = (r3 * r24)
			K[22] = fma(K[28], r12, r20)
			K[23] = fma(K[28], r20, r12)
			K[18] = (r4 * r24)
			K[19] = (r1 * r24)
			r24 = (0.0 - r16)
			K[26] = fma(K[28], r29, r24)
			r24 = (r19 * D[6][1])
			r29 = (r19 * D[5][1])
			r16 = (r19 * D[4][1])
			r19 = fma(r18, D[6][2], r24)
			r24 = fma(r18, D[5][2], r29)
			r29 = fma(r18, D[4][2], r16)
			r18 = fma(r7, D[4][3], r29)
			r29 = fma(r7, D[5][3], r24)
			K[10] = (r18 + D[4][4])
			r18 = fma(r7, D[6][3], r19)
			K[15] = (r29 + D[5][4])
			K[14] = (r18 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-2), r6)
			r6 = (K[29] * r5)
			r5 = (K[8] * r8)
			r8 = (K[16] * r7)
			r7 = (r6 * K[27])
			r9 = (r6 * K[22])
			r10 = (0.0 * r6)
			r11 = (r6 * K[21])
			r6 = fma(r5, K[13], r7)
			r7 = fma(r5, K[18], r9)
			r9 = fma(0.0, r5, r10)
			r10 = fma(K[23], r8, r6)
			r6 = (0.0 - r5)
			r5 = fma(K[28], r6, r11)
			r11 = fma(K[26], r8, r7)
			r7 = (0.0 + r10)
			r10 = fma(K[19], r8, r5)
			r5 = (0.0 + r11)
			r11 = (r7 * K[25])
			r6 = fma(0.0, r8, r9)
			r8 = fma(r5, K[12], r11)
			r11 = (r7 * K[30])
			r9 = (0.0 + r10)
			r10 = (r7 * K[11])
			r7 = (r6 + 1.0)
			r6 = fma(r5, K[24], r11)
			r11 = fma(r9, K[9], r8)
			r8 = fma(r5, K[20], r10)
			r5 = fma(r9, K[7], r6)
			r6 = fma(K[10], r7, r11)
			r11 = fma(r9, K[17], r8)
			r8 = fma(K[15], r7, r5)
			r5 = (r6 * W[11][1])
			r9 = (r6 * W[9][1])
			r10 = (r6 * W[8][1])
			r12 = (r6 * W[10][1])
			r6 = fma(K[14], r7, r11)
			r11 = fma(r8, W[11][2], r5)
			r5 = fma(r8, W[9][2], r9)
			r9 = fma(r8, W[8][2], r10)
			r10 = fma(r8, W[10][2], r12)
			r8 = fma(r6, W[11][3], r11)
			r11 = fma(r6, W[9][3], r5)
			r5 = fma(r6, W[8][3], r9)
			r9 = fma(r6, W[10][3], r10)
			r10 = (r8 + W[11][4])
			r8 = (r11 + W[9][4])
			r11 = (r5 + W[8][4])
			r5 = (r9 + W[10][4])
			r2 = r11
			r4 = r8
			r1 = r5
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

