-- oink.industries
-- lua source: lua/zarev/vp/za0209/cmn_ready_foot_tp12_01__uni.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r6 > 0.0)
			r6 = (r5 > 0.0)
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = mn(0.0, r4)
			r12 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r12 = 0
			end
			K[25] = r12
			if r6 then
				r13 = rsq(r9)
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r5 + (-0.0))
			r5 = clamp(r13, 0.0, 1.0)
			r13 = r9
			if r10 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[21] = r15
			if r10 then
				r15 = (r12 * D[9][1])
				K[8] = r15
			else
				K[8] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[23] = r14
			if r11 then
				r14 = (r8 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[10] = r15
			if r10 then
				r15 = (r12 * D[10][1])
				K[25] = r15
			end
			r15 = (r5 + r7)
			if r11 then
				r7 = (r8 * D[10][2])
				r2 = r7
			end
			K[27] = r2
			if (not r10) then
				K[21] = 0
			end
			if (not r11) then
				K[27] = 0
			end
			if (not r11) then
				K[10] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if r6 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[7] = r10
			if r6 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[19] = r11
			if r6 then
				r11 = (r9 * D[10][3])
				r13 = r11
			end
			K[18] = r13
			if (not r6) then
				K[18] = 0
			end
			if (not r6) then
				K[19] = 0
			end
			if (not r6) then
				K[7] = 0
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = (r4 * 2.0)
			r13 = floor(r6)
			r6 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r9 = (r13 < 0.0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = (r13 > 0.0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = (r3 + 0)
			r2 = (r4 + r6)
			r7 = (r11 * 2.0)
			r8 = floor(r7)
			r7 = (r6 * 2.0)
			r5 = fma(r9, 0, 1)
			r12 = fma(r9, 1.3333332008785725, 0.74000000953674316)
			r14 = fma(r9, 0, 1)
			r9 = floor(r7)
			r7 = (r3 + (-0.43999999761581421))
			r16 = (r8 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r10)
			r10 = (r16 + r13)
			r13 = (r8 > 0.0)
			r8 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.15000000596046448))
			r16 = (r3 >= 0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = fma(0, r7, 1)
			r19 = fma(0.21428572188834749, r7, 1.1200000047683716)
			r20 = fma(0, r7, 1)
			r7 = (0.0 - r17)
			r17 = (r7 + r8)
			r8 = (r9 < 0.0)
			r7 = (r8 and 1.0 or 0.0)
			r8 = (r9 > 0.0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = fma(r13, 0, 1)
			r21 = (r3 >= 0.15000000596046448)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(r13, 0.62068969769653737, 0.93999999761581421)
			r23 = (0.0 - r7)
			r7 = (r23 + r9)
			r9 = fma(r13, 0, 1)
			r13 = (r6 + r11)
			r23 = (r1 * (-0.074000599547213899))
			r24 = (r4 + r11)
			r25 = fma(r2, 0.5, (-0.5))
			r2 = fma(r18, (-0.74000000953674316), 0.74000000953674316)
			r26 = fma(r18, (-1), 1)
			r27 = fma(r18, (-1), 1)
			r28 = exp2(r23)
			r23 = (0.0 - r22)
			r29 = fma(r18, r23, r18)
			r18 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = fma(r13, 0.5, (-0.5))
			r13 = fma(r24, 0.5, (-0.5))
			r24 = (r25 * 0)
			r25 = (r7 * 0)
			r7 = (r3 >= 0.43999999761581421)
			r32 = (r7 and 1.0 or 0.0)
			r7 = (r31 * 0.01745329238474369)
			r31 = (r13 * 0)
			r13 = fma(r14, r29, r27)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = fma(r24, 2.0, 0)
			r24 = (0.0 - r32)
			r14 = fma(r22, r24, r22)
			r22 = fma(r7, 2.0, 0.01745329238474369)
			r7 = fma(r31, 2.0, 0)
			r31 = fma(r28, (-19.999995231629555), 19.999995231629555)
			r28 = (0.0 - r3)
			r24 = fma(r32, r28, r32)
			r28 = fma(r5, r29, r26)
			r5 = fma(r12, r29, r2)
			r2 = A.ScaleAttr[2]
			r29 = (r17 * 0)
			r17 = (r27 * r25)
			r12 = (r10 * 0)
			r10 = fma(r9, r14, r13)
			r13 = fma(r8, r14, r28)
			r8 = fma(r21, r14, r5)
			r14 = (r22 * r29)
			r5 = fma(r17, (-2.0), r27)
			r27 = (r25 * r18)
			r25 = (r12 * r30)
			r17 = (r29 * r23)
			r29 = fma(r16, r24, r13)
			r13 = fma(r19, r24, r8)
			r8 = A.ScaleAttr[3]
			r19 = fma(r20, r24, r10)
			r10 = fma(r14, (-2.0), r22)
			r14 = fma(r27, (-2.0), r18)
			r18 = fma(r25, (-2.0), r30)
			r25 = fma(r17, (-2.0), r23)
			r23 = (r7 * r12)
			r12 = (r4 + (-0.5))
			r4 = (r11 + (-0.5))
			r11 = (r6 + (-0.5))
			r6 = fma(r23, (-2.0), r7)
			r23 = fma(r12, 0.087266460061073303, r14)
			r12 = fma(r4, 0.087266460061073303, r18)
			r18 = A.ScaleAttr[4]
			r4 = fma(r11, 6.2831854820251465, r25)
			r25 = fma(r3, 1.2400000095367432, r13)
			r13 = (r1 + D[2][4])
			r1 = fma(r3, 1, r29)
			r29 = fma(r5, r31, r23)
			r23 = fma(r6, r31, r12)
			r6 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r11 = fma(r10, r31, r4)
			r10 = (r25 * r2)
			r25 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r31 = fma(r3, 1, r19)
			r3 = (r15 * r1)
			r1 = sin(r23)
			K[16] = (r10 * D[3][3])
			r10 = cos(r29)
			r15 = cos(r23)
			r23 = sin(r29)
			r29 = cos(r11)
			r19 = (r31 * r8)
			r31 = sin(r11)
			K[22] = (r3 * D[3][2])
			r3 = (r13 * (-0.11247471066569367))
			r11 = exp2(r3)
			r3 = fma((-12.826839130869992), r11, 12.826839130869992)
			r11 = (0.0 - r3)
			r3 = (r13 + r11)
			r11 = (r3 * 13.333335452609928)
			r3 = (r11 * 0)
			r11 = (r3 * 0)
			r8 = (r3 * (-1))
			r14 = (r3 * 0)
			r3 = (r13 * (-0.11247471066569367))
			r13 = exp2(r3)
			r3 = fma(r13, (-13.333335452609928), 13.333335452609928)
			K[12] = (0.0 - r1)
			K[13] = (r15 * r29)
			K[9] = (r19 * D[3][4])
			r19 = fma(r3, r6, r11)
			K[11] = (r15 * r10)
			r11 = (r10 * r29)
			r6 = (r23 * r31)
			r13 = fma(r3, r12, r8)
			r8 = (r23 * r29)
			r29 = (r10 * r31)
			K[14] = (r15 * r31)
			K[15] = (r15 * r23)
			K[29] = fma(r1, r11, r6)
			r15 = fma(r3, r5, r14)
			r14 = (0.0 - r8)
			K[17] = fma(r1, r29, r14)
			r14 = (0.0 - r29)
			K[20] = fma(r1, r8, r14)
			r14 = fma(r19, r18, r25)
			r19 = fma(r15, r18, r4)
			K[26] = fma(r1, r6, r11)
			r6 = fma(r13, r18, r2)
			r2 = (r14 * D[4][1])
			r18 = (r14 * D[5][1])
			r13 = fma(r6, D[4][2], r2)
			r2 = (r14 * D[6][1])
			r14 = fma(r6, D[5][2], r18)
			r18 = fma(r19, D[4][3], r13)
			r13 = fma(r6, D[6][2], r2)
			r2 = fma(r19, D[5][3], r14)
			K[24] = (r18 + D[4][4])
			K[28] = (r2 + D[5][4])
			r2 = fma(r19, D[6][3], r13)
			K[30] = (r2 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r8)
			r8 = (K[22] * r6)
			r6 = (r5 * K[12])
			r9 = fma(r8, K[13], r6)
			r6 = (K[9] * r7)
			r7 = (r5 * K[11])
			r10 = fma(K[14], r6, r9)
			r9 = (r5 * K[15])
			r11 = fma(r8, K[29], r7)
			r7 = (0.0 + r10)
			r10 = fma(r8, K[20], r9)
			r9 = (0.0 * r5)
			r5 = fma(K[17], r6, r11)
			r11 = (r7 * K[21])
			r12 = fma(K[26], r6, r10)
			r10 = fma(0.0, r8, r9)
			r9 = (0.0 + r5)
			r5 = (r7 * K[8])
			r8 = (0.0 + r12)
			r12 = fma(r9, K[23], r11)
			r11 = fma(0.0, r6, r10)
			r6 = fma(r9, K[10], r5)
			r5 = (r7 * K[25])
			r7 = fma(r8, K[7], r12)
			r12 = (r11 + 1.0)
			r11 = fma(r8, K[19], r6)
			r6 = fma(r9, K[27], r5)
			r9 = fma(K[24], r12, r7)
			r7 = fma(K[28], r12, r11)
			r11 = fma(r8, K[18], r6)
			r6 = (r9 * W[11][1])
			r8 = (r9 * W[10][1])
			r5 = (r9 * W[8][1])
			r10 = (r9 * W[9][1])
			r9 = fma(K[30], r12, r11)
			r11 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[10][2], r8)
			r8 = fma(r7, W[8][2], r5)
			r5 = fma(r7, W[9][2], r10)
			r10 = fma(r9, W[11][3], r11)
			r11 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[8][3], r8)
			r8 = fma(r9, W[9][3], r5)
			r5 = (r10 + W[11][4])
			r10 = (r11 + W[10][4])
			r11 = (r6 + W[8][4])
			r6 = (r8 + W[9][4])
			r3 = r11
			r4 = r6
			r1 = r10
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

