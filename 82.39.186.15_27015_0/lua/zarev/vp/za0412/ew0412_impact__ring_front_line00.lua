-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_impact__ring_front_line00.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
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
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[21] = r9
			else
				K[21] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[12] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = (r4 + r2)
			r10 = (r2 + r11)
			r12 = (r4 + r11)
			r9 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = floor(r5)
			r5 = (r3 + (-0.14000000059604645))
			r6 = fma(1.1255715526616081, r5, 0.62726998329162598)
			r13 = fma(1.1255715526616081, r5, 0.62726998329162598)
			r14 = fma(1.1255715526616081, r5, 0.62726998329162598)
			r5 = (r11 * 2.0)
			r15 = (r12 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = floor(r5)
			r5 = (r12 > 0.0)
			r12 = (r5 and 1.0 or 0.0)
			r5 = (r2 * 2.0)
			r17 = (r3 + (-0.0099999997764825821))
			r18 = floor(r5)
			r5 = (0.0 - r16)
			r16 = (r5 + r12)
			r12 = (r3 + (-0.4699999988079071))
			r5 = fma(r17, 1.7948460007268041, 0.39394000172615051)
			r19 = fma(r17, 1.7948460007268041, 0.39394000172615051)
			r20 = fma(r17, 1.7948460007268041, 0.39394000172615051)
			r17 = (r3 + (-0.68999999761581421))
			r21 = (r3 + (-0.2800000011920929))
			r22 = fma(r12, 0.26172724778937884, 0.915149986743927)
			r23 = fma(r12, 0.26172724778937884, 0.915149986743927)
			r24 = fma(r12, 0.26172724778937884, 0.915149986743927)
			r12 = (r15 < 0.0)
			r25 = (r12 and 1.0 or 0.0)
			r12 = fma(0.087967802724778249, r17, 0.97272998094558716)
			r26 = fma(0.087967802724778249, r17, 0.97272998094558716)
			r27 = fma(0.087967802724778249, r17, 0.97272998094558716)
			r17 = (r15 > 0.0)
			r15 = (r17 and 1.0 or 0.0)
			r17 = fma(0.68578940549385436, r21, 0.78485000133514404)
			r28 = fma(0.68578940549385436, r21, 0.78485000133514404)
			r29 = fma(0.68578940549385436, r21, 0.78485000133514404)
			r21 = (r3 >= 0.0099999997764825821)
			r30 = (r21 and 1.0 or 0.0)
			r21 = (r18 < 0.0)
			r31 = (r21 and 1.0 or 0.0)
			r21 = (r18 > 0.0)
			r18 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r25)
			r25 = (r21 + r15)
			r15 = fma(r30, (-0.39394000172615051), 0.39394000172615051)
			r21 = (r1 * (-0.014499555797527194))
			r32 = fma(r30, (-0.39394000172615051), 0.39394000172615051)
			r33 = (0.0 - r31)
			r31 = (r33 + r18)
			r33 = (r9 * 0)
			r9 = (r7 * 0)
			r7 = (r10 * 0.052359879016876221)
			r10 = (r3 >= 0.14000000059604645)
			r18 = (r10 and 1.0 or 0.0)
			r10 = (r31 * 0)
			r31 = fma(r33, 2.0, 0)
			r33 = exp2(r21)
			r21 = fma(r9, 2.0, 0)
			r9 = fma(r7, 2.0, 0.12217304855585098)
			r7 = fma(r30, (-0.39394000172615051), 0.39394000172615051)
			r34 = (r3 >= 0.2800000011920929)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (0.0 - r18)
			r36 = fma(r30, r34, r30)
			r34 = (r25 * 0)
			r25 = (r16 * 0)
			r16 = (0.0 - r35)
			r30 = fma(r18, r16, r18)
			r18 = fma(r5, r36, r7)
			r5 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r37 = (r3 >= 0.4699999988079071)
			r38 = (r37 and 1.0 or 0.0)
			r37 = fma(r19, r36, r15)
			r19 = fma(r20, r36, r32)
			r36 = (r31 * r10)
			r32 = fma(r6, r30, r18)
			r18 = (0.0 - r38)
			r6 = fma(r35, r18, r35)
			r35 = fma(r13, r30, r37)
			r13 = A.ScaleAttr[2]
			r37 = fma(r33, (-100.00009536752259), 100.00009536752259)
			r33 = fma(r14, r30, r19)
			r14 = fma(r36, (-2.0), r31)
			r31 = fma(r17, r6, r32)
			r17 = fma(r28, r6, r35)
			r28 = (r21 * r34)
			r35 = (r1 + D[2][4])
			r1 = fma(r29, r6, r33)
			r33 = A.ScaleAttr[4]
			r29 = (r9 * r25)
			r6 = fma(r28, (-2.0), r21)
			r21 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r36 = (r3 >= 0.68999999761581421)
			r19 = (r36 and 1.0 or 0.0)
			r36 = (r34 * r7)
			r34 = fma(r29, (-2.0), r9)
			r29 = (r10 * r5)
			r10 = (r25 * r16)
			r25 = (0.0 - r19)
			r9 = fma(r38, r25, r38)
			r25 = fma(r36, (-2.0), r7)
			r36 = (r3 >= 1)
			r3 = (r36 and 1.0 or 0.0)
			r36 = fma(r29, (-2.0), r5)
			r29 = fma(r10, (-2.0), r16)
			r10 = fma(r22, r9, r31)
			r22 = fma(r23, r9, r17)
			r17 = fma(r24, r9, r1)
			r24 = (r4 + (-0.5))
			r4 = (0.0 - r3)
			r9 = fma(r19, r4, r19)
			r19 = (r2 + (-0.5))
			r2 = (r11 + (-0.5))
			r11 = ((-0.029146317580716615) * r35)
			r4 = exp2(r11)
			r11 = fma((-49.498363421199251), r4, 49.498363421199251)
			r4 = (0.0 - r11)
			r11 = (r4 + r35)
			r4 = (r11 * 50.000047683761295)
			r11 = (r4 * 0)
			r4 = (r11 * 0)
			r1 = (r11 * 1)
			r23 = (r11 * 0)
			r11 = ((-0.029146317580716615) * r35)
			r35 = exp2(r11)
			r11 = fma(r35, (-50.000047683761295), 50.000047683761295)
			r35 = fma(r24, 0, r36)
			r24 = fma(r2, 3.1415927410125732, r29)
			r29 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r36 = A.LocalPosAttr[3]
			r31 = fma(r12, r9, r10)
			r10 = A.ScaleAttr[3]
			r12 = fma(r19, 0.61086523532867432, r25)
			r19 = fma(r14, r37, r35)
			r14 = fma(r34, r37, r24)
			r24 = fma(r26, r9, r22)
			r26 = fma(r27, r9, r17)
			r17 = fma(r11, r21, r4)
			r21 = fma(r6, r37, r12)
			r6 = fma(r11, r28, r1)
			r28 = sin(r19)
			r1 = cos(r19)
			r19 = fma(r3, 1, r24)
			r24 = cos(r14)
			r37 = fma(r11, r32, r23)
			r11 = sin(r14)
			r14 = fma(r3, 1, r31)
			r31 = fma(r3, 1, r26)
			r26 = (r19 * r13)
			K[16] = sin(r21)
			r13 = fma(r37, r33, r36)
			r36 = cos(r21)
			r21 = (r8 * r14)
			r8 = fma(r17, r33, r29)
			r29 = fma(r6, r33, r2)
			r2 = (r31 * r10)
			K[17] = (r26 * D[3][3])
			r26 = (r28 * r24)
			r31 = (r11 * r1)
			K[22] = (r21 * D[3][2])
			r21 = (r28 * r11)
			K[28] = (r2 * D[3][4])
			r2 = (r1 * r24)
			r10 = (0.0 - r31)
			K[25] = fma(K[16], r26, r10)
			K[30] = (r24 * r36)
			K[11] = (r28 * r36)
			K[8] = fma(K[16], r21, r2)
			K[13] = fma(K[16], r2, r21)
			K[14] = (r11 * r36)
			r11 = (0.0 - r26)
			K[15] = fma(K[16], r31, r11)
			r11 = (r8 * D[6][1])
			r31 = (r8 * D[5][1])
			K[18] = (r1 * r36)
			r36 = (r8 * D[4][1])
			r8 = fma(r29, D[6][2], r11)
			r11 = fma(r29, D[4][2], r36)
			r36 = fma(r29, D[5][2], r31)
			r31 = fma(r13, D[4][3], r11)
			r11 = fma(r13, D[5][3], r36)
			K[24] = (r31 + D[4][4])
			K[26] = (r11 + D[5][4])
			r11 = fma(r13, D[6][3], r8)
			K[9] = (r11 + D[6][4])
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-2), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[17] * r8)
			r8 = (K[22] * r6)
			r6 = (K[28] * r7)
			r7 = (r5 * K[25])
			r9 = (r5 * K[11])
			r10 = (r5 * K[8])
			r11 = fma(r8, K[30], r7)
			r7 = (0.0 * r5)
			r5 = (0.0 - r8)
			r12 = fma(K[16], r5, r9)
			r5 = fma(r8, K[14], r10)
			r10 = fma(K[13], r6, r11)
			r11 = fma(0.0, r8, r7)
			r7 = fma(K[15], r6, r5)
			r5 = (0.0 + r10)
			r10 = fma(K[18], r6, r12)
			r12 = (0.0 + r7)
			r7 = (r5 * K[29])
			r8 = fma(0.0, r6, r11)
			r11 = (r5 * K[19])
			r6 = fma(r12, K[23], r7)
			r7 = (0.0 + r10)
			r10 = (r5 * K[27])
			r5 = fma(r12, K[7], r11)
			r11 = (r8 + 1.0)
			r8 = fma(r7, K[20], r6)
			r6 = fma(r12, K[12], r10)
			r12 = fma(r7, K[21], r5)
			r5 = fma(K[24], r11, r8)
			r8 = fma(r7, K[10], r6)
			r6 = fma(K[26], r11, r12)
			r12 = (r5 * W[11][1])
			r7 = (r5 * W[9][1])
			r10 = (r5 * W[8][1])
			r9 = (r5 * W[10][1])
			r5 = fma(K[9], r11, r8)
			r11 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[9][2], r7)
			r7 = fma(r6, W[8][2], r10)
			r10 = fma(r6, W[10][2], r9)
			r9 = fma(r5, W[11][3], r11)
			r11 = fma(r5, W[9][3], r12)
			r12 = fma(r5, W[8][3], r7)
			r7 = fma(r5, W[10][3], r10)
			r5 = (r9 + W[11][4])
			r9 = (r11 + W[9][4])
			r11 = (r12 + W[8][4])
			r12 = (r7 + W[10][4])
			r3 = r11
			r4 = r9
			r1 = r12
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

