-- oink.industries
-- lua source: lua/zarev/vp/za0084/ew0084_bullet__thunder_ring_l_02.lua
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
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = A.RandomAttr[1]
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r4)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r7)
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			if r11 then
				r10 = rsq(r4)
				r4 = r10
			else
				r4 = 0
			end
			r10 = mn(0.0, r5)
			r12 = r4
			if r6 then
				r4 = rsq(r7)
				r7 = r4
			else
				r7 = 0
			end
			r4 = r7
			if (not r11) then
				r12 = 0
			end
			K[25] = r12
			if r2 then
				r13 = rsq(r8)
				r8 = r13
			else
				r8 = 0
			end
			r13 = (r10 + (-0.0))
			r10 = clamp(r13, 0.0, 1.0)
			r13 = r8
			if r11 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[21] = r15
			if r11 then
				r15 = (r12 * D[9][1])
				K[8] = r15
			else
				K[8] = 0
			end
			if r6 then
				r15 = (r7 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[23] = r14
			if r6 then
				r14 = (r7 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[9] = r15
			if r11 then
				r15 = (r12 * D[10][1])
				K[25] = r15
			end
			r15 = (r10 + r9)
			if r6 then
				r10 = (r7 * D[10][2])
				r4 = r10
			end
			K[26] = r4
			if (not r11) then
				K[21] = 0
			end
			if (not r6) then
				K[26] = 0
			end
			if (not r6) then
				K[9] = 0
			end
			if (not r6) then
				K[23] = 0
			end
			if r2 then
				r6 = (r8 * D[8][3])
				r11 = r6
			else
				r11 = 0
			end
			K[24] = r11
			if r2 then
				r11 = (r8 * D[9][3])
				r6 = r11
			else
				r6 = 0
			end
			K[10] = r6
			if r2 then
				r6 = (r8 * D[10][3])
				r13 = r6
			end
			K[18] = r13
			if (not r2) then
				K[18] = 0
			end
			if (not r2) then
				K[10] = 0
			end
			if (not r2) then
				K[24] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r6 = (r5 * 2.0)
			r8 = floor(r6)
			r6 = (r2 * 2.0)
			r11 = floor(r6)
			r6 = (r13 * 2.0)
			r4 = floor(r6)
			r6 = (r8 < 0.0)
			r10 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.51999998092651367))
			r9 = (0.0 - r10)
			r10 = (r9 + r8)
			r9 = fma(r6, 0.19230768789906458, 0.14000000059604645)
			r8 = fma(r6, 0.65384618470654798, 0.12999999523162842)
			r12 = fma(r6, 0.19230768789906458, 0.14000000059604645)
			r6 = (r11 < 0.0)
			r14 = (r6 and 1.0 or 0.0)
			r6 = fma(r7, 0.083333343681361527, 0.23999999463558197)
			r16 = fma(r7, (-0.1875), 0.4699999988079071)
			r17 = (r11 > 0.0)
			r11 = (r17 and 1.0 or 0.0)
			r17 = fma(r7, 0.083333343681361527, 0.23999999463558197)
			r7 = (r5 + r13)
			r18 = (r5 + r2)
			r19 = (r3 >= 0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r14)
			r14 = (r19 + r11)
			r19 = (r4 < 0.0)
			r11 = (r19 and 1.0 or 0.0)
			r19 = fma(r20, (-0.14000000059604645), 0.14000000059604645)
			r21 = (r4 > 0.0)
			r4 = (r21 and 1.0 or 0.0)
			r21 = fma(r7, 0.5, (-0.5))
			r7 = fma(r18, 0.5, (-0.5))
			r18 = (r1 * (-0.15200313166341733))
			r22 = fma(r20, (-0.12999999523162842), 0.12999999523162842)
			r23 = (0.0 - r11)
			r11 = (r23 + r4)
			r4 = (r21 * 0)
			r21 = (r7 * 0)
			r7 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = (r2 + r13)
			r26 = (r3 >= 0.51999998092651367)
			r27 = (r26 and 1.0 or 0.0)
			r26 = exp2(r18)
			r18 = fma(r20, (-0.14000000059604645), 0.14000000059604645)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = (r10 * 0)
			r10 = fma(r25, 0.5, (-0.5))
			r25 = (0.0 - r27)
			r29 = fma(r20, r25, r20)
			r20 = (r14 * 0)
			r14 = (r11 * 1)
			r11 = fma(r4, 2.0, 0)
			r4 = fma(r21, 2.0, 0)
			r21 = (r10 * 0)
			r10 = fma(r9, r29, r19)
			r9 = (0.0 - r3)
			r19 = fma(r27, r9, r27)
			r27 = fma(r12, r29, r18)
			r18 = (r11 * r28)
			r12 = fma(r8, r29, r22)
			r29 = fma(r21, 2.0, 0)
			r21 = (r4 * r20)
			r22 = fma(r6, r19, r10)
			r10 = fma(r17, r19, r27)
			r27 = A.ScaleAttr[2]
			r17 = fma(r26, (-9.9999976158147774), 9.9999976158147774)
			r26 = A.ScaleAttr[3]
			r6 = (r29 * r14)
			r8 = A.ScaleAttr[4]
			r9 = (r28 * r24)
			r28 = (r20 * r7)
			r20 = (r14 * r23)
			r14 = fma(r16, r19, r12)
			r19 = fma(r3, 0.2800000011920929, r22)
			r22 = fma(r21, (-2.0), r4)
			r4 = fma(r9, (-2.0), r24)
			r9 = fma(r6, (-2.0), r29)
			r6 = fma(r28, (-2.0), r7)
			r28 = (r13 + (-0.5))
			r13 = fma(r20, (-2.0), r23)
			r23 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = fma(r18, (-2.0), r11)
			r11 = fma(r28, 6.2831854820251465, r4)
			r28 = fma(r3, 0.37999999523162842, r14)
			r14 = fma(r23, 6.2831854820251465, r6)
			r23 = fma(r5, 6.2831854820251465, r13)
			r13 = fma(r3, 0.2800000011920929, r10)
			r10 = fma(r2, r17, r11)
			r11 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r5 = (r15 * r19)
			r19 = (r28 * r27)
			r28 = fma(r22, r17, r14)
			r14 = fma(r9, r17, r23)
			r9 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r22 = (r1 + D[2][4])
			r1 = (r13 * r26)
			r13 = cos(r10)
			r26 = sin(r10)
			r10 = cos(r28)
			r27 = sin(r28)
			K[29] = (r19 * D[3][3])
			r19 = cos(r14)
			r28 = sin(r14)
			K[19] = (r5 * D[3][2])
			r5 = (r22 * (-0.029146317580716615))
			r14 = exp2(r5)
			r5 = fma((-49.498363421199251), r14, 49.498363421199251)
			r14 = (0.0 - r5)
			r5 = (r22 + r14)
			r14 = (r5 * 50.000047683761295)
			r5 = (r14 * 0)
			r14 = (r5 * 0)
			r15 = (r5 * (-1))
			r6 = (r5 * 0)
			r5 = (r22 * (-0.029146317580716615))
			r22 = exp2(r5)
			r5 = fma(r22, (-50.000047683761295), 50.000047683761295)
			K[14] = (0.0 - r26)
			K[16] = (r13 * r19)
			K[12] = (r13 * r10)
			K[11] = (r1 * D[3][4])
			r1 = (r10 * r19)
			r22 = (r27 * r28)
			r4 = fma(r5, r11, r14)
			r11 = (r10 * r28)
			r10 = (r27 * r19)
			K[30] = (r13 * r28)
			K[20] = (r13 * r27)
			K[7] = fma(r26, r1, r22)
			r27 = fma(r5, r2, r15)
			r2 = fma(r5, r3, r6)
			r6 = (0.0 - r10)
			K[27] = fma(r26, r11, r6)
			r6 = (0.0 - r11)
			K[28] = fma(r26, r10, r6)
			r6 = fma(r4, r8, r9)
			r4 = fma(r27, r8, r23)
			K[13] = fma(r26, r22, r1)
			r1 = (r6 * D[4][1])
			r26 = fma(r2, r8, r17)
			r8 = (r6 * D[6][1])
			r17 = (r6 * D[5][1])
			r6 = fma(r4, D[4][2], r1)
			r1 = fma(r4, D[6][2], r8)
			r8 = fma(r4, D[5][2], r17)
			r17 = fma(r26, D[4][3], r6)
			r6 = fma(r26, D[5][3], r8)
			K[22] = (r17 + D[4][4])
			r17 = fma(r26, D[6][3], r1)
			K[17] = (r6 + D[5][4])
			K[15] = (r17 + D[6][4])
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
			r5 = (K[29] * r8)
			r8 = (K[19] * r6)
			r6 = (r5 * K[14])
			r9 = fma(r8, K[16], r6)
			r6 = (r5 * K[12])
			r10 = (K[11] * r7)
			r7 = fma(K[30], r10, r9)
			r9 = (r5 * K[20])
			r11 = fma(r8, K[7], r6)
			r6 = (0.0 * r5)
			r5 = (0.0 + r7)
			r7 = fma(r8, K[28], r9)
			r9 = fma(K[27], r10, r11)
			r11 = fma(0.0, r8, r6)
			r6 = (0.0 + r9)
			r9 = (r5 * K[21])
			r8 = fma(K[13], r10, r7)
			r7 = (r5 * K[8])
			r12 = fma(r6, K[23], r9)
			r9 = (0.0 + r8)
			r8 = fma(0.0, r10, r11)
			r11 = (r5 * K[25])
			r5 = fma(r6, K[9], r7)
			r7 = fma(r9, K[24], r12)
			r12 = (r8 + 1.0)
			r8 = fma(r6, K[26], r11)
			r11 = fma(r9, K[10], r5)
			r5 = fma(K[22], r12, r7)
			r7 = fma(r9, K[18], r8)
			r8 = fma(K[17], r12, r11)
			r11 = (r5 * W[0][1])
			r9 = (r5 * W[1][1])
			r6 = fma(K[15], r12, r7)
			r12 = (r5 * W[2][1])
			r7 = (r5 * W[9][1])
			r10 = fma(r8, W[0][2], r11)
			r11 = fma(r8, W[1][2], r9)
			r9 = (r5 * W[3][1])
			r13 = fma(r8, W[2][2], r12)
			r12 = fma(r8, W[9][2], r7)
			r7 = fma(r6, W[0][3], r10)
			r10 = fma(r6, W[1][3], r11)
			r11 = fma(r8, W[3][2], r9)
			r9 = fma(r6, W[2][3], r13)
			r13 = (r7 + W[0][4])
			r7 = (r10 + W[1][4])
			r10 = fma(r6, W[3][3], r11)
			r11 = (r9 + W[2][4])
			r9 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r10 + W[3][4])
			r10 = (r11 + 0.5)
			r11 = fma(r7, W[7][2], r9)
			r9 = fma(r7, W[6][2], r14)
			r14 = (r5 * W[11][1])
			r7 = (r5 * W[8][1])
			r5 = fma(r10, W[7][3], r11)
			r11 = fma(r10, W[6][3], r9)
			r9 = fma(r8, W[11][2], r14)
			r14 = fma(r8, W[8][2], r7)
			r7 = fma(r6, W[9][3], r12)
			r12 = fma(r13, W[7][4], r5)
			r5 = fma(r13, W[6][4], r11)
			r11 = (1.0 / r12)
			r12 = fma(r6, W[11][3], r9)
			r9 = fma(r6, W[8][3], r14)
			r6 = (r7 + W[9][4])
			r7 = (r12 + W[11][4])
			r12 = (r9 + W[8][4])
			r9 = (r5 * r11)
			r11 = (r9 * r7)
			r4 = r12
			r3 = r6
			r1 = r11
			r2 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

