-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_bullet__aura.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r6)
			r9 = (r7 > 0.0)
			r7 = sqrt(r8)
			r10 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			if r9 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = (r7 > 0.0)
			r7 = r2
			if r10 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r9) then
				r7 = 0
			end
			K[25] = r7
			r6 = (r11 + (-0.0))
			r11 = clamp(r6, 0.0, 1.0)
			if (not r10) then
				r2 = 0
			end
			K[11] = r2
			if r12 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = r8
			if r9 then
				r8 = (r7 * D[8][1])
				K[30] = r8
			else
				K[30] = 0
			end
			if r9 then
				r8 = (r7 * D[9][1])
				K[18] = r8
			else
				K[18] = 0
			end
			if r10 then
				r8 = (r2 * D[8][2])
				r13 = r8
			else
				r13 = 0
			end
			K[8] = r13
			if r10 then
				r13 = (r2 * D[9][2])
				r8 = r13
			else
				r8 = 0
			end
			r13 = (r11 + r5)
			K[28] = r8
			if r9 then
				r9 = (r7 * D[10][1])
				K[25] = r9
			end
			if r10 then
				r9 = (r2 * D[10][2])
				K[11] = r9
			end
			if (not r10) then
				K[28] = 0
			end
			if (not r10) then
				K[8] = 0
			end
			if (not r12) then
				r6 = 0
			end
			K[15] = r6
			if r12 then
				r10 = (r6 * D[8][3])
				K[27] = r10
			else
				K[27] = 0
			end
			if r12 then
				r10 = (r6 * D[9][3])
				K[7] = r10
			else
				K[7] = 0
			end
			if r12 then
				r12 = (r6 * D[10][3])
				K[15] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r12 * 2.0)
			r2 = (r9 < 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = floor(r10)
			r10 = (r9 > 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.10999999940395355))
			r8 = fma(6.8888873435833453, r10, 3)
			r11 = fma(6.8888873435833453, r10, 3)
			r5 = fma(6.8888873435833453, r10, 3)
			r10 = (r6 * 2.0)
			r14 = (r3 + 0)
			r15 = floor(r10)
			r10 = (r2 < 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (r2 > 0.0)
			r2 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.62999999523162842))
			r17 = (r3 + (-0.36000001430511475))
			r18 = fma(r14, 8.2727280978328963, 2.0899999141693115)
			r19 = fma(r14, 8.2727280978328963, 2.0899999141693115)
			r20 = fma(r14, 8.2727280978328963, 2.0899999141693115)
			r14 = fma(r10, 0.94594567600526458, 4.6500000953674316)
			r21 = fma(r10, 0.94594567600526458, 4.6500000953674316)
			r22 = (0.0 - r7)
			r7 = (r22 + r9)
			r9 = (r3 + (-0.20000000298023224))
			r22 = fma(1.4444440519858504, r17, 4.2600002288818359)
			r23 = fma(1.4444440519858504, r17, 4.2600002288818359)
			r24 = fma(1.4444440519858504, r17, 4.2600002288818359)
			r17 = fma(r10, 0.94594567600526458, 4.6500000953674316)
			r10 = (0.0 - r16)
			r16 = (r10 + r2)
			r2 = (r4 + r12)
			r10 = (r12 + r6)
			r25 = (r4 + r6)
			r26 = fma(4.0000018626450169, r9, 3.619999885559082)
			r27 = fma(4.0000018626450169, r9, 3.619999885559082)
			r28 = fma(4.0000018626450169, r9, 3.619999885559082)
			r9 = (r15 < 0.0)
			r29 = (r9 and 1.0 or 0.0)
			r9 = fma(r2, 0.5, (-0.5))
			r2 = (r15 > 0.0)
			r15 = (r2 and 1.0 or 0.0)
			r2 = fma(r10, 0.5, (-0.5))
			r10 = fma(r25, 0.5, (-0.5))
			r25 = (r9 * 0)
			r9 = (0.0 - r29)
			r29 = (r9 + r15)
			r9 = (r2 * 0.01745329238474369)
			r2 = (r10 * 0)
			r10 = (r3 >= 0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 0.10999999940395355)
			r30 = (r10 and 1.0 or 0.0)
			r10 = (r1 * (-0.029146317580716615))
			r31 = fma(r25, 2.0, 0)
			r25 = fma(r9, 2.0, 0.034906584769487381)
			r9 = fma(r2, 2.0, 0)
			r2 = fma(r15, (-2.0899999141693115), 2.0899999141693115)
			r32 = fma(r15, (-2.0899999141693115), 2.0899999141693115)
			r33 = fma(r15, (-2.0899999141693115), 2.0899999141693115)
			r34 = (0.0 - r30)
			r35 = fma(r15, r34, r15)
			r15 = A.InitRotateAttr[1]
			r34 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r37 = (r3 >= 0.20000000298023224)
			r38 = (r37 and 1.0 or 0.0)
			r37 = (r29 * 0)
			r29 = exp2(r10)
			r10 = (0.0 - r38)
			r39 = fma(r30, r10, r30)
			r30 = fma(r19, r35, r32)
			r19 = fma(r18, r35, r2)
			r2 = (r3 >= 0.36000001430511475)
			r18 = (r2 and 1.0 or 0.0)
			r2 = fma(r20, r35, r33)
			r35 = fma(r11, r39, r30)
			r11 = (r7 * 0)
			r7 = fma(r8, r39, r19)
			r19 = (0.0 - r18)
			r8 = fma(r38, r19, r38)
			r38 = fma(r5, r39, r2)
			r5 = (r3 >= 0.62999999523162842)
			r39 = (r5 and 1.0 or 0.0)
			r5 = fma(r29, (-50.000047683761295), 50.000047683761295)
			r29 = (r16 * 0)
			r16 = (r25 * r37)
			r2 = fma(r26, r8, r7)
			r26 = A.ScaleAttr[2]
			r7 = (r9 * r11)
			r19 = (0.0 - r39)
			r30 = fma(r18, r19, r18)
			r19 = fma(r27, r8, r35)
			r35 = A.ScaleAttr[3]
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = (r31 * r29)
			r18 = fma(r28, r8, r38)
			r8 = (r29 * r15)
			r29 = (r37 * r34)
			r37 = (r11 * r36)
			r11 = fma(r22, r30, r2)
			r22 = (0.0 - r3)
			r2 = fma(r39, r22, r39)
			r22 = fma(r27, (-2.0), r31)
			r27 = fma(r16, (-2.0), r25)
			r25 = fma(r8, (-2.0), r15)
			r15 = fma(r29, (-2.0), r34)
			r29 = fma(r37, (-2.0), r36)
			r36 = fma(r23, r30, r19)
			r23 = (r6 + (-0.5))
			r6 = fma(r24, r30, r18)
			r18 = (r4 + (-0.5))
			r4 = (r12 + (-0.5))
			r12 = fma(r14, r2, r11)
			r14 = fma(r23, 0, r29)
			r23 = fma(r21, r2, r36)
			r36 = A.ScaleAttr[4]
			r21 = fma(r17, r2, r6)
			r6 = fma(r18, 0, r25)
			r25 = fma(r4, 6.2831854820251465, r15)
			r4 = fma(r3, 5, r12)
			r12 = fma(r7, (-2.0), r9)
			r9 = (r1 + D[2][4])
			r1 = fma(r3, 5, r23)
			r23 = fma(r22, r5, r6)
			r6 = fma(r27, r5, r25)
			r25 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r7 = fma(r3, 5, r21)
			r21 = (r13 * r4)
			r13 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r15 = fma(r12, r5, r14)
			r14 = (r9 * r9)
			r5 = (r1 * r26)
			r26 = cos(r23)
			r1 = sin(r23)
			r23 = (r14 * 0)
			r14 = sin(r15)
			r12 = cos(r15)
			K[26] = (r5 * D[3][3])
			r5 = cos(r6)
			r15 = sin(r6)
			r6 = (r7 * r35)
			r35 = (r23 * 0.5)
			r7 = (r35 * (-1))
			r35 = (r23 * 0.5)
			r18 = (r35 * 0)
			K[17] = (r21 * D[3][2])
			r21 = (r23 * 0.5)
			r23 = (r21 * 0)
			r21 = fma(r9, r25, r23)
			K[20] = (r12 * r5)
			K[19] = (0.0 - r14)
			K[23] = (r12 * r26)
			K[22] = (r6 * D[3][4])
			r6 = (r26 * r5)
			r23 = (r1 * r15)
			r25 = fma(r9, r27, r7)
			r7 = (r26 * r15)
			r26 = (r1 * r5)
			K[29] = (r12 * r15)
			K[9] = fma(r14, r6, r23)
			K[10] = (r12 * r1)
			r1 = fma(r9, r22, r18)
			r18 = fma(r21, r36, r13)
			r21 = (0.0 - r26)
			K[12] = fma(r14, r7, r21)
			r21 = (0.0 - r7)
			K[14] = fma(r14, r26, r21)
			r21 = fma(r1, r36, r3)
			r3 = fma(r25, r36, r4)
			K[16] = fma(r14, r23, r6)
			r14 = (r18 * D[4][1])
			r23 = (r18 * D[6][1])
			r6 = (r18 * D[5][1])
			r18 = fma(r3, D[4][2], r14)
			r14 = fma(r3, D[5][2], r6)
			r6 = fma(r21, D[4][3], r18)
			r18 = fma(r3, D[6][2], r23)
			r23 = fma(r21, D[5][3], r14)
			K[24] = (r6 + D[4][4])
			r6 = fma(r21, D[6][3], r18)
			K[13] = (r23 + D[5][4])
			K[21] = (r6 + D[6][4])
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
			r5 = (K[26] * r8)
			r8 = (K[17] * r6)
			r6 = (r5 * K[19])
			r9 = fma(r8, K[20], r6)
			r6 = (r5 * K[23])
			r10 = (K[22] * r7)
			r7 = fma(K[29], r10, r9)
			r9 = fma(r8, K[9], r6)
			r6 = (r5 * K[10])
			r11 = (0.0 + r7)
			r7 = fma(K[12], r10, r9)
			r9 = (0.0 * r5)
			r5 = fma(r8, K[14], r6)
			r6 = (r11 * K[30])
			r12 = (0.0 + r7)
			r7 = fma(0.0, r8, r9)
			r8 = fma(K[16], r10, r5)
			r5 = (r11 * K[18])
			r9 = fma(r12, K[8], r6)
			r6 = fma(0.0, r10, r7)
			r10 = (0.0 + r8)
			r8 = (r11 * K[25])
			r11 = fma(r12, K[28], r5)
			r5 = fma(r10, K[27], r9)
			r9 = (r6 + 1.0)
			r6 = fma(r12, K[11], r8)
			r12 = fma(r10, K[7], r11)
			r11 = fma(K[24], r9, r5)
			r5 = fma(r10, K[15], r6)
			r10 = fma(K[13], r9, r12)
			r12 = (r11 * W[0][1])
			r6 = (r11 * W[1][1])
			r8 = (r11 * W[2][1])
			r7 = fma(K[21], r9, r5)
			r5 = (r11 * W[9][1])
			r9 = fma(r10, W[0][2], r12)
			r12 = fma(r10, W[1][2], r6)
			r6 = fma(r10, W[2][2], r8)
			r8 = (r11 * W[3][1])
			r13 = (r11 * W[8][1])
			r14 = fma(r10, W[9][2], r5)
			r5 = fma(r7, W[0][3], r9)
			r9 = fma(r7, W[1][3], r12)
			r12 = fma(r7, W[2][3], r6)
			r6 = fma(r10, W[3][2], r8)
			r8 = fma(r10, W[8][2], r13)
			r13 = (r5 + W[0][4])
			r5 = (r9 + W[1][4])
			r9 = (r12 + W[2][4])
			r12 = fma(r7, W[3][3], r6)
			r6 = fma(r7, W[9][3], r14)
			r14 = fma(r7, W[8][3], r8)
			r8 = (r13 * W[7][1])
			r15 = (r13 * W[6][1])
			r13 = (r9 + 0.20000000298023224)
			r9 = (r12 + W[3][4])
			r12 = (r6 + W[9][4])
			r6 = (r14 + W[8][4])
			r4 = r12
			r12 = fma(r5, W[7][2], r8)
			r2 = r6
			r6 = fma(r5, W[6][2], r15)
			r15 = (r11 * W[11][1])
			r11 = fma(r13, W[7][3], r12)
			r12 = fma(r13, W[6][3], r6)
			r13 = fma(r10, W[11][2], r15)
			r15 = fma(r9, W[7][4], r11)
			r11 = fma(r9, W[6][4], r12)
			r9 = (1.0 / r15)
			r15 = fma(r7, W[11][3], r13)
			r13 = (r15 + W[11][4])
			r3 = r13
			r15 = (r11 * r9)
			r11 = (r15 * r13)
			r1 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

