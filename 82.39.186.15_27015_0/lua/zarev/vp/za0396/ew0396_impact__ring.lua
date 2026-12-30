-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_impact__ring.lua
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
		K[5] = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r1 = trunc(r3)
		r3 = toint(r1)
		K[6] = (K[5] >= r3)
		K[7] = (not K[6])
		if K[6] then
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[6] then
			r2 = (r1 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[7]) then
		else
			r2 = (D[8][1] * D[8][1])
			r1 = (D[9][1] * D[9][1])
			r4 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r5 = fma(D[9][2], D[9][2], r1)
			r1 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r6 = fma(D[8][3], D[8][3], r4)
			r4 = sqrt(r6)
			r7 = fma(D[9][3], D[9][3], r5)
			r5 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r1)
			r1 = sqrt(r8)
			r9 = (r4 > 0.0)
			r4 = A.ScaleAttr[1]
			r10 = (r5 > 0.0)
			r5 = (r1 > 0.0)
			if r9 then
				r1 = rsq(r6)
				r6 = r1
			else
				r6 = 0
			end
			r1 = mn(0.0, r2)
			r11 = r6
			if r10 then
				r6 = rsq(r7)
				r7 = r6
			else
				r7 = 0
			end
			r6 = r7
			if (not r9) then
				r11 = 0
			end
			K[45] = r11
			if r5 then
				r12 = rsq(r8)
				r8 = r12
			else
				r8 = 0
			end
			r12 = (r1 + (-0.0))
			r1 = clamp(r12, 0.0, 1.0)
			r12 = r8
			if r9 then
				r13 = (r11 * D[8][1])
				r14 = r13
			else
				r14 = 0
			end
			K[13] = r14
			if r9 then
				r14 = (r11 * D[9][1])
				K[20] = r14
			else
				K[20] = 0
			end
			if r10 then
				r14 = (r7 * D[8][2])
				r13 = r14
			else
				r13 = 0
			end
			K[16] = r13
			if r10 then
				r13 = (r7 * D[9][2])
				r14 = r13
			else
				r14 = 0
			end
			K[22] = r14
			if r9 then
				r14 = (r11 * D[10][1])
				K[45] = r14
			end
			r14 = (r1 + r4)
			if r10 then
				r4 = (r7 * D[10][2])
				r6 = r4
			end
			K[15] = r6
			if (not r9) then
				K[13] = 0
			end
			if (not r10) then
				K[15] = 0
			end
			if (not r10) then
				K[22] = 0
			end
			if (not r10) then
				K[16] = 0
			end
			if r5 then
				r10 = (r8 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[19] = r9
			if r5 then
				r9 = (r8 * D[9][3])
				r10 = r9
			else
				r10 = 0
			end
			K[23] = r10
			if r5 then
				r10 = (r8 * D[10][3])
				r12 = r10
			end
			K[14] = r12
			if (not r5) then
				K[14] = 0
			end
			if (not r5) then
				K[23] = 0
			end
			if (not r5) then
				K[19] = 0
			end
			r5 = (1.0 / r3)
			r3 = (K[5] * r5)
			r5 = A.RandomAttr[2]
			r12 = A.RandomAttr[3]
			r10 = (r3 + (-0.40000000596046448))
			r8 = (r2 + r5)
			r9 = (r5 + r12)
			r6 = (r2 + r12)
			r4 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = fma(r6, 0.5, (-0.5))
			r6 = (K[5] * (-0.10469736757103847))
			r7 = (r2 * 2.0)
			r1 = floor(r7)
			r7 = exp2(r6)
			r6 = (r1 < 0.0)
			r11 = (r6 and 1.0 or 0.0)
			r6 = (r1 > 0.0)
			r1 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r13 = (r3 + (-0.18000000715255737))
			r15 = (0.0 - r11)
			r11 = (r15 + r1)
			r1 = (r5 * 2.0)
			r15 = floor(r1)
			r1 = fma(r6, 10.944444168497027, 1)
			r16 = fma(r6, 7.1666661699613137, 0)
			r17 = fma(3.0454549087473204, r13, 2.9700000286102295)
			r18 = fma(r6, 10.944444168497027, 1)
			r6 = (r12 * 2.0)
			r19 = fma(3.4090909275634229, r13, 1.2899999618530273)
			r20 = floor(r6)
			r6 = fma(3.0454549087473204, r13, 2.9700000286102295)
			r13 = (r3 >= 0)
			r21 = (r13 and 1.0 or 0.0)
			r13 = fma(r10, 1.283332916928658, 3.6400001049041748)
			r22 = (r3 >= 0.18000000715255737)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r11 * 0)
			r11 = A.ScaleAttr[4]
			r24 = (r15 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r15 > 0.0)
			r15 = (r24 and 1.0 or 0.0)
			r24 = fma(r21, 0, 0)
			r26 = fma(r21, (-1), 1)
			r27 = fma(r21, (-1), 1)
			r28 = (0.0 - r23)
			r29 = fma(r21, r28, r21)
			r21 = fma(r10, 1.283332916928658, 3.6400001049041748)
			r28 = (r20 < 0.0)
			r30 = (r28 and 1.0 or 0.0)
			r28 = (r20 > 0.0)
			r20 = (r28 and 1.0 or 0.0)
			r28 = fma(r10, (-0.49999992549419331), 2.0399999618530273)
			r10 = (0.0 - r25)
			r25 = (r10 + r15)
			r10 = fma(r1, r29, r27)
			r1 = (r3 >= 0.40000000596046448)
			r27 = (r1 and 1.0 or 0.0)
			r1 = (r4 * 0)
			r4 = (r3 >= 1)
			r3 = (r4 and 1.0 or 0.0)
			r4 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = (0.0 - r30)
			r30 = (r32 + r20)
			r32 = (r9 * 0)
			r9 = fma(r16, r29, r24)
			r24 = (0.0 - r27)
			r16 = fma(r23, r24, r23)
			r23 = fma(r18, r29, r26)
			r26 = fma(r1, 2.0, 0)
			r1 = (r8 * 0)
			r8 = (0.0 - r3)
			r29 = fma(r27, r8, r27)
			r27 = (r25 * 0)
			r25 = fma(r17, r16, r10)
			r17 = fma(r19, r16, r9)
			r19 = fma(r6, r16, r23)
			r6 = A.ScaleAttr[2]
			r23 = fma(r1, 2.0, 0)
			r1 = (r30 * 0)
			r30 = (r26 * r27)
			r16 = fma(r32, 2.0, 0)
			r32 = fma(r28, r29, r17)
			r17 = fma(r7, (-14.285715745420021), 14.285715745420021)
			r7 = (r23 * r1)
			r28 = fma(r30, (-2.0), r26)
			r26 = fma(r13, r29, r25)
			r13 = (r27 * r4)
			r27 = (r22 * r31)
			r25 = (r1 * r15)
			r1 = (r16 * r22)
			r22 = fma(r21, r29, r19)
			r19 = fma(r13, (-2.0), r4)
			r13 = (r2 + (-0.5))
			r2 = fma(r27, (-2.0), r31)
			r31 = (r12 + (-0.5))
			r12 = fma(r25, (-2.0), r15)
			r15 = (r5 + (-0.5))
			r5 = fma(r1, (-2.0), r16)
			r1 = fma(r13, 0, r19)
			r19 = A.ScaleAttr[3]
			r13 = fma(r7, (-2.0), r23)
			r23 = fma(r31, 0, r2)
			r2 = (K[5] + D[2][4])
			r31 = fma(r15, 0, r12)
			r12 = fma(r3, 4.4099998474121094, r26)
			r26 = fma(r28, r17, r1)
			r1 = fma(r3, 1.7400000095367432, r32)
			r32 = fma(r5, r17, r23)
			K[38] = A.LocalVecAttr[1]
			K[18] = A.LocalVecAttr[2]
			K[17] = A.LocalVecAttr[3]
			r23 = fma(r3, 4.4099998474121094, r22)
			r3 = fma(r13, r17, r31)
			r17 = (r2 * r2)
			r13 = (r14 * r12)
			r12 = (r1 * r6)
			r6 = cos(r26)
			r1 = sin(r26)
			r26 = (r17 * 0)
			r17 = cos(r32)
			K[35] = sin(r32)
			r32 = sin(r3)
			K[30] = (r13 * D[3][2])
			r13 = cos(r3)
			K[21] = (r12 * D[3][3])
			r12 = (r23 * r19)
			r23 = (r26 * 0.5)
			r19 = (r23 * (-1))
			r23 = (r26 * 0.5)
			r3 = (r23 * 0)
			r23 = (r26 * 0.5)
			r26 = (r23 * 0)
			K[46] = (r12 * D[3][4])
			r12 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r31 = (r1 * r13)
			r22 = (r6 * r13)
			K[33] = (r17 * r13)
			r13 = (r6 * r32)
			K[29] = (r17 * r1)
			K[41] = (r17 * r6)
			r6 = (r1 * r32)
			r1 = (r17 * r32)
			r17 = fma(r2, K[38], r26)
			K[37] = fma(K[35], r22, r6)
			r26 = (0.0 - r13)
			K[39] = fma(K[35], r31, r26)
			r26 = fma(r2, K[18], r19)
			r19 = fma(r2, K[17], r3)
			r2 = (0.0 - r31)
			r31 = fma(K[35], r13, r2)
			K[9] = (0.0 - r1)
			r1 = fma(K[35], r6, r22)
			r6 = fma(r17, r11, r12)
			r12 = fma(r26, r11, r23)
			r23 = fma(r19, r11, r14)
			K[10] = (0.0 - r31)
			r31 = (r6 * D[6][1])
			r14 = (r6 * D[4][1])
			K[12] = (0.0 - r1)
			r1 = (r6 * D[5][1])
			r6 = fma(r12, D[6][2], r31)
			r31 = fma(r12, D[4][2], r14)
			r14 = fma(r12, D[5][2], r1)
			r1 = fma(r23, D[6][3], r6)
			r6 = fma(r23, D[4][3], r31)
			r31 = (K[5] * K[5])
			K[27] = fma(r23, D[5][3], r14)
			K[24] = (r6 + D[4][4])
			K[31] = (r1 + D[6][4])
			r1 = (r31 * 0)
			r31 = (K[5] < 0.0010000000474974513)
			K[32] = (K[27] + D[5][4])
			r6 = (r1 * 0.5)
			r23 = (r6 * (-1))
			r6 = (r1 * 0.5)
			r14 = (r6 * 0)
			K[8] = (0.0 - K[24])
			r6 = (r1 * 0.5)
			r1 = (r6 * 0)
			r6 = fma(K[5], K[38], r1)
			r1 = fma(K[5], K[18], r23)
			K[49] = (0.0 - K[32])
			r23 = fma(K[5], K[17], r14)
			K[34] = r6
			K[25] = r1
			K[28] = r23
			if r31 then
				r31 = (K[38] * K[38])
				r23 = fma(K[18], K[18], r31)
				r31 = fma(K[17], K[17], r23)
				r23 = rsq(r31)
				r31 = (r23 * K[18])
				r1 = (r23 * K[38])
				r6 = (r23 * K[17])
				r23 = fma(r31, (-0.0010000000474974513), r26)
				r31 = fma(r1, (-0.0010000000474974513), r17)
				r1 = fma(r6, (-0.0010000000474974513), r19)
				K[34] = r31
				K[25] = r23
				K[28] = r1
			end
			K[50] = (0.0 - K[31])
			r1 = (0.0 - K[34])
			r23 = (r17 + r1)
			r1 = (0.0 - K[25])
			r17 = (r26 + r1)
			r26 = (0.0 - K[28])
			K[36] = (r19 + r26)
			r19 = (r23 * D[6][1])
			r26 = (r23 * D[5][1])
			r1 = (r23 * D[4][1])
			r23 = fma(r17, D[6][2], r19)
			r19 = fma(r17, D[5][2], r26)
			r26 = fma(r17, D[4][2], r1)
			r1 = fma(K[36], D[6][3], r23)
			K[42] = fma(K[36], D[5][3], r19)
			r19 = fma(K[36], D[4][3], r26)
			K[40] = (0.0 + r1)
			K[43] = (0.0 + K[42])
			K[44] = (0.0 + r19)
			r19 = (0.0 - W[17][1])
			r1 = (K[24] + r19)
			r19 = (0.0 - W[17][2])
			r26 = (K[32] + r19)
			K[11] = (0.0 - K[32])
			K[26] = (0.0 - K[31])
			r19 = (r1 * r1)
			r1 = (0.0 - W[17][3])
			r23 = (K[31] + r1)
			r1 = fma(r26, r26, r19)
			K[47] = (0.0 - K[24])
			r19 = fma(r23, r23, r1)
			r23 = sqrt(r19)
			r19 = mn(r23, 3)
			K[48] = (r19 * 0.33333333333333331)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[46] * r7)
			r7 = (K[30] * r6)
			r6 = (K[21] * r8)
			r8 = (0.0 - r5)
			r9 = (K[35] * r8)
			r8 = fma(r7, K[33], r9)
			r9 = (r5 * K[29])
			r10 = (r5 * K[41])
			r11 = fma(r6, K[9], r8)
			r8 = fma(r7, K[37], r10)
			r10 = fma(r7, K[39], r9)
			r9 = fma(r6, K[10], r8)
			r8 = (0.0 + r11)
			r11 = (0.0 * r5)
			r5 = fma(r6, K[12], r10)
			r10 = (0.0 + r9)
			r9 = (r8 * K[13])
			r12 = (r8 * K[45])
			r13 = fma(0.0, r7, r11)
			r11 = (r8 * K[20])
			r8 = fma(r10, K[16], r9)
			r9 = (0.0 + r5)
			r5 = fma(r10, K[15], r12)
			r12 = (0.0 - r6)
			r6 = fma(0.0, r12, r13)
			r13 = fma(r10, K[22], r11)
			r11 = fma(r9, K[19], r8)
			r8 = fma(r9, K[14], r5)
			r5 = (r6 + 1.0)
			r6 = fma(r9, K[23], r13)
			r13 = K[27]
			r9 = fma(K[24], r5, r11)
			r11 = r9
			r10 = fma(K[31], r5, r8)
			r8 = r10
			r12 = fma(K[32], r5, r6)
			r6 = (K[8] + r9)
			r5 = r12
			r7 = (K[49] + r12)
			r14 = (r6 * r6)
			r15 = (K[50] + r10)
			r16 = fma(r7, r7, r14)
			r14 = fma(r15, r15, r16)
			r16 = sqrt(r14)
			r17 = (r16 > 0.0)
			r18 = K[36]
			r19 = K[42]
			r20 = r16
			r16 = K[44]
			r21 = K[43]
			r22 = K[40]
			if r17 then
				r17 = (0.0 < D[2][4])
				if r17 then
					r13 = D[2][4]
				end
				if r17 then
					r23 = (1.0 / r13)
					r18 = r23
				end
				r23 = r18
				if r17 then
					r13 = (K[44] * r18)
					r19 = r13
				end
				r13 = r19
				if r17 then
					r19 = (K[43] * r18)
					r20 = r19
				end
				r19 = r20
				if r17 then
					r20 = (K[40] * r18)
					r23 = r20
				end
				r20 = r23
				if (not r17) then
					r17 = (K[5] + 1.0)
					r23 = (r17 * r17)
					r18 = (r23 * 0)
					r23 = (r18 * 0.5)
					r24 = (r23 * (-1))
					r23 = (r18 * 0.5)
					r25 = (r23 * 0)
					r23 = (r18 * 0.5)
					r18 = (r23 * 0)
					r23 = fma(r17, K[38], r18)
					r18 = fma(r17, K[18], r24)
					r24 = (0.0 - K[34])
					r26 = (r23 + r24)
					r24 = fma(r17, K[17], r25)
					r17 = (0.0 - K[25])
					r25 = (r18 + r17)
					r17 = (r26 * D[6][1])
					r18 = (r26 * D[4][1])
					r23 = (r26 * D[5][1])
					r26 = (0.0 - K[28])
					r27 = (r24 + r26)
					r24 = fma(r25, D[6][2], r17)
					r17 = fma(r25, D[4][2], r18)
					r18 = fma(r25, D[5][2], r23)
					r25 = fma(r27, D[6][3], r24)
					r24 = fma(r27, D[4][3], r17)
					r17 = fma(r27, D[5][3], r18)
					r27 = (0.0 + r25)
					r25 = (0.0 + r24)
					r24 = (0.0 + r17)
					r16 = r25
					r21 = r24
					r22 = r27
					r13 = r25
					r19 = r24
					r20 = r27
				end
				r27 = (r16 * r16)
				r24 = rsq(r14)
				r14 = fma(r21, r21, r27)
				r27 = fma(r22, r22, r14)
				r14 = (r6 * r24)
				r6 = sqrt(r27)
				r25 = (r7 * r24)
				r7 = (r15 * r24)
				r15 = (r6 > 0.0)
				if r15 then
					r15 = (r13 * 0)
					r13 = rsq(r27)
					r27 = (r13 * r16)
					r16 = (r13 * r21)
					r21 = (r14 * r27)
					r14 = (r13 * r22)
					r22 = fma(r25, r16, r21)
					r25 = (r19 * 0)
					r19 = fma(r7, r14, r22)
					r22 = (r20 * 0)
					r20 = fma(r19, r15, r9)
					r9 = fma(r19, r25, r12)
					r12 = fma(r19, r22, r10)
					r5 = r9
					r8 = r12
					r11 = r20
				end
			end
			r20 = (K[11] + r5)
			r5 = (K[26] + r8)
			r8 = (K[47] + r11)
			r11 = fma(K[48], r8, K[24])
			r8 = fma(K[48], r20, K[32])
			r20 = fma(K[48], r5, K[31])
			r5 = (r11 * W[11][1])
			r12 = (r11 * W[10][1])
			r9 = (r11 * W[9][1])
			r10 = (r11 * W[8][1])
			r11 = fma(r8, W[11][2], r5)
			r5 = fma(r8, W[10][2], r12)
			r12 = fma(r8, W[9][2], r9)
			r9 = fma(r8, W[8][2], r10)
			r8 = fma(r20, W[11][3], r11)
			r11 = fma(r20, W[10][3], r5)
			r5 = fma(r20, W[9][3], r12)
			r12 = fma(r20, W[8][3], r9)
			r20 = (r8 + W[11][4])
			r8 = (r11 + W[10][4])
			r11 = (r5 + W[9][4])
			r5 = (r12 + W[8][4])
			r3 = r5
			r4 = r11
			r1 = r8
			r2 = r20
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

