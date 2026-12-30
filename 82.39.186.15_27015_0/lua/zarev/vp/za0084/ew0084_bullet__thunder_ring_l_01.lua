-- oink.industries
-- lua source: lua/zarev/vp/za0084/ew0084_bullet__thunder_ring_l_01.lua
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
				K[8] = r6
			else
				K[8] = 0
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
				K[25] = r11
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
			r5 = (r2 * 2.0)
			r10 = floor(r5)
			r5 = (r11 * 2.0)
			r12 = (r7 < 0.0)
			r9 = (r12 and 1.0 or 0.0)
			r12 = floor(r5)
			r5 = (r7 > 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r6 = (r10 < 0.0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = fma(r5, 0.59090907243657687, 0.079999998211860657)
			r14 = fma(r5, 0.82013641335821375, 0.079999998211860657)
			r15 = fma(r5, 0.59090907243657687, 0.079999998211860657)
			r5 = (r3 + (-0.52999997138977051))
			r16 = (0.0 - r9)
			r9 = (r16 + r7)
			r16 = (r10 > 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = (r12 < 0.0)
			r7 = (r16 and 1.0 or 0.0)
			r16 = (r3 + (-0.2199999988079071))
			r17 = fma(0.27659571769821584, r5, 0.31000000238418579)
			r18 = fma(0.34042550358312668, r5, 0.40000000596046448)
			r19 = fma(0.27659571769821584, r5, 0.31000000238418579)
			r5 = (r12 > 0.0)
			r12 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r13)
			r13 = (r5 + r10)
			r5 = (r3 >= 0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r7)
			r7 = (r5 + r12)
			r12 = (r4 + r2)
			r5 = (r3 >= 0.2199999988079071)
			r20 = (r5 and 1.0 or 0.0)
			r5 = fma(r10, (-0.079999998211860657), 0.079999998211860657)
			r21 = fma(r10, (-0.079999998211860657), 0.079999998211860657)
			r22 = fma(r16, 0.32258070253309185, 0.20999999344348907)
			r23 = fma(r16, 0.45022583913493269, 0.26043000817298889)
			r24 = fma(r12, 0.5, (-0.5))
			r12 = fma(r16, 0.32258070253309185, 0.20999999344348907)
			r16 = (r2 + r11)
			r25 = (r4 + r11)
			r26 = fma(r10, (-0.079999998211860657), 0.079999998211860657)
			r27 = (0.0 - r20)
			r28 = fma(r10, r27, r10)
			r27 = fma(r16, 0.5, (-0.5))
			r16 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r25, 0.5, (-0.5))
			r25 = (r24 * 0)
			r24 = (r3 >= 0.52999997138977051)
			r31 = (r24 and 1.0 or 0.0)
			r24 = (r13 * 0)
			r13 = (r27 * 0)
			r27 = (r30 * 0)
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = fma(r25, 2.0, 0)
			r25 = fma(r6, r28, r26)
			r26 = (0.0 - r31)
			r6 = fma(r20, r26, r20)
			r20 = fma(r13, 2.0, 0)
			r13 = fma(r27, 2.0, 0)
			r27 = fma(r14, r28, r5)
			r5 = A.ScaleAttr[2]
			r14 = fma(r15, r28, r21)
			r15 = (0.0 - r3)
			r28 = fma(r31, r15, r31)
			r31 = (r7 * 1)
			r7 = (r30 * r24)
			r15 = (r9 * 0)
			r9 = fma(r22, r6, r25)
			r22 = fma(r23, r6, r27)
			r23 = fma(r12, r6, r14)
			r12 = (r20 * r31)
			r6 = fma(r7, (-2.0), r30)
			r30 = (r24 * r16)
			r24 = (r15 * r29)
			r7 = (r31 * r10)
			r31 = fma(r17, r28, r9)
			r9 = fma(r18, r28, r22)
			r22 = fma(r19, r28, r23)
			r23 = fma(r12, (-2.0), r20)
			r20 = fma(r30, (-2.0), r16)
			r16 = A.ScaleAttr[3]
			r30 = fma(r24, (-2.0), r29)
			r29 = fma(r7, (-2.0), r10)
			r7 = (r13 * r15)
			r15 = (r4 + (-0.5))
			r4 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = fma(r3, 0.56000000238418579, r9)
			r9 = fma(r7, (-2.0), r13)
			r13 = fma(r15, 6.2831854820251465, r20)
			r20 = fma(r4, 6.2831854820251465, r30)
			r30 = A.ScaleAttr[4]
			r4 = fma(r11, 6.2831854820251465, r29)
			r29 = (r2 * r5)
			r2 = (r1 + D[2][4])
			r5 = fma(r3, 0.43999999761581421, r31)
			r31 = fma(r6, r1, r13)
			r13 = fma(r9, r1, r20)
			r9 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r11 = fma(r23, r1, r4)
			r1 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r15 = fma(r3, 0.43999999761581421, r22)
			K[12] = (r29 * D[3][3])
			r29 = cos(r13)
			r22 = cos(r31)
			r3 = sin(r13)
			r13 = (r8 * r5)
			r5 = sin(r31)
			r31 = cos(r11)
			r8 = (r15 * r16)
			r15 = sin(r11)
			K[17] = (r13 * D[3][2])
			r13 = (r2 * (-0.029146317580716615))
			r11 = exp2(r13)
			r13 = fma((-49.498363421199251), r11, 49.498363421199251)
			r11 = (0.0 - r13)
			r13 = (r2 + r11)
			r11 = (r13 * 50.000047683761295)
			r13 = (r11 * 0)
			r11 = (r13 * 0)
			r16 = (r13 * (-1))
			r7 = (r13 * 0)
			r13 = (r2 * (-0.029146317580716615))
			r2 = exp2(r13)
			r13 = fma(r2, (-50.000047683761295), 50.000047683761295)
			r2 = fma(r13, r9, r11)
			K[14] = (0.0 - r3)
			K[9] = (r29 * r31)
			K[10] = (r8 * D[3][4])
			K[11] = (r29 * r22)
			r8 = (r5 * r15)
			r11 = (r22 * r31)
			r9 = fma(r13, r20, r16)
			r16 = (r5 * r31)
			K[15] = fma(r3, r11, r8)
			r31 = (r22 * r15)
			K[21] = (r29 * r15)
			K[22] = (r29 * r5)
			r5 = fma(r13, r6, r7)
			r13 = fma(r2, r30, r1)
			r2 = (0.0 - r16)
			K[19] = fma(r3, r31, r2)
			r2 = (0.0 - r31)
			K[30] = fma(r3, r16, r2)
			r2 = fma(r9, r30, r4)
			r9 = fma(r5, r30, r23)
			K[28] = fma(r3, r8, r11)
			r11 = (r13 * D[4][1])
			r3 = (r13 * D[6][1])
			r8 = (r13 * D[5][1])
			r13 = fma(r2, D[4][2], r11)
			r11 = fma(r2, D[5][2], r8)
			r8 = fma(r9, D[4][3], r13)
			r13 = fma(r2, D[6][2], r3)
			r3 = fma(r9, D[5][3], r11)
			K[24] = (r8 + D[4][4])
			r8 = fma(r9, D[6][3], r13)
			K[26] = (r3 + D[5][4])
			K[16] = (r8 + D[6][4])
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
			r5 = (K[12] * r8)
			r8 = (K[17] * r6)
			r6 = (r5 * K[14])
			r9 = fma(r8, K[9], r6)
			r6 = (K[10] * r7)
			r7 = (r5 * K[11])
			r10 = fma(r8, K[15], r7)
			r7 = fma(K[21], r6, r9)
			r9 = (r5 * K[22])
			r11 = fma(K[19], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[30], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r8, r7)
			r7 = fma(K[28], r6, r5)
			r5 = (r10 * K[8])
			r8 = fma(r9, K[23], r11)
			r11 = fma(0.0, r6, r12)
			r12 = (0.0 + r7)
			r7 = (r10 * K[27])
			r10 = fma(r9, K[7], r5)
			r5 = fma(r12, K[20], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r9, K[25], r7)
			r9 = fma(r12, K[13], r10)
			r10 = fma(K[24], r8, r5)
			r5 = fma(r12, K[18], r11)
			r11 = fma(K[26], r8, r9)
			r9 = (r10 * W[0][1])
			r12 = (r10 * W[1][1])
			r7 = fma(K[16], r8, r5)
			r8 = (r10 * W[2][1])
			r5 = (r10 * W[11][1])
			r6 = fma(r11, W[0][2], r9)
			r9 = fma(r11, W[1][2], r12)
			r12 = (r10 * W[3][1])
			r13 = fma(r11, W[2][2], r8)
			r8 = fma(r11, W[11][2], r5)
			r5 = fma(r7, W[0][3], r6)
			r6 = fma(r7, W[1][3], r9)
			r9 = fma(r11, W[3][2], r12)
			r12 = fma(r7, W[2][3], r13)
			r13 = fma(r7, W[11][3], r8)
			r8 = (r5 + W[0][4])
			r5 = (r6 + W[1][4])
			r6 = fma(r7, W[3][3], r9)
			r9 = (r12 + W[2][4])
			r12 = (r13 + W[11][4])
			r13 = (r8 * W[7][1])
			r14 = (r8 * W[6][1])
			r8 = (r6 + W[3][4])
			r6 = (r9 + 0.5)
			r9 = fma(r5, W[7][2], r13)
			r13 = fma(r5, W[6][2], r14)
			r5 = (r10 * W[9][1])
			r14 = (r10 * W[8][1])
			r10 = fma(r6, W[7][3], r9)
			r9 = fma(r6, W[6][3], r13)
			r13 = fma(r11, W[9][2], r5)
			r5 = fma(r11, W[8][2], r14)
			r11 = fma(r8, W[7][4], r10)
			r10 = fma(r8, W[6][4], r9)
			r8 = (1.0 / r11)
			r11 = fma(r7, W[9][3], r13)
			r13 = fma(r7, W[8][3], r5)
			r5 = (r11 + W[9][4])
			r11 = (r13 + W[8][4])
			r13 = (r10 * r8)
			r10 = (r13 * r12)
			r4 = r11
			r3 = r5
			r1 = r10
			r2 = r12
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

