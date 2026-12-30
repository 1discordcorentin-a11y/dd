-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_impact__ring_front.lua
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
			r2 = A.RandomAttr[1]
			r1 = (D[8][1] * D[8][1])
			r4 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r1)
			r1 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[10][2], D[10][2], r1)
			r1 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r1)
			r7 = mn(0.0, r2)
			r8 = sqrt(r5)
			r9 = fma(D[10][3], D[10][3], r4)
			r4 = sqrt(r9)
			r10 = (r7 + (-0.0))
			r7 = clamp(r10, 0.0, 1.0)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r12 = (r4 > 0.0)
			r13 = D[10][3]
			r14 = r4
			r4 = r8
			if r10 then
				r8 = rsq(r1)
				r13 = r8
			end
			r8 = r13
			if (not r10) then
				r8 = 0
			end
			K[45] = r8
			if r11 then
				r13 = rsq(r5)
				r5 = r13
			else
				r5 = 0
			end
			r13 = r5
			if (not r10) then
				r14 = 0
			end
			K[13] = r14
			if (not r10) then
				r4 = 0
			end
			K[50] = r4
			if (not r11) then
				r13 = 0
			end
			K[25] = r13
			if r12 then
				r4 = rsq(r9)
				r9 = r4
			else
				r9 = 0
			end
			r4 = r9
			if r10 then
				r9 = (r8 * D[8][1])
				K[50] = r9
			end
			if r10 then
				r9 = (r8 * D[9][1])
				K[13] = r9
			end
			if r11 then
				r9 = (r13 * D[8][2])
				r14 = r9
			else
				r14 = 0
			end
			K[22] = r14
			if r11 then
				r14 = (r13 * D[9][2])
				r9 = r14
			else
				r9 = 0
			end
			r14 = (r7 + r6)
			K[14] = r9
			if r10 then
				r10 = (r8 * D[10][1])
				K[45] = r10
			end
			if r11 then
				r10 = (r13 * D[10][2])
				K[25] = r10
			end
			if (not r11) then
				K[14] = 0
			end
			if (not r11) then
				K[22] = 0
			end
			if (not r12) then
				r4 = 0
			end
			K[40] = r4
			if r12 then
				r11 = (r4 * D[8][3])
				K[23] = r11
			else
				K[23] = 0
			end
			if r12 then
				r11 = (r4 * D[9][3])
				K[15] = r11
			else
				K[15] = 0
			end
			if r12 then
				r12 = (r4 * D[10][3])
				K[40] = r12
			end
			r12 = (1.0 / r3)
			r3 = (K[5] * r12)
			r12 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r11 = (r3 + (-0.40000000596046448))
			r10 = (r2 + r12)
			r13 = (r12 + r4)
			r8 = (r2 + r4)
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r13, 0.5, (-0.5))
			r13 = fma(r8, 0.5, (-0.5))
			r8 = (K[5] * (-0.10469736757103847))
			r7 = exp2(r8)
			r8 = (r2 * 2.0)
			r6 = floor(r8)
			r8 = (r6 < 0.0)
			r5 = (r8 and 1.0 or 0.0)
			r8 = (r6 > 0.0)
			r6 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.18000000715255737))
			r1 = (r3 + 0)
			r15 = (0.0 - r5)
			r5 = (r15 + r6)
			r6 = (r12 * 2.0)
			r15 = floor(r6)
			r6 = fma(3.0454549087473204, r8, 2.9700000286102295)
			r16 = (r4 * 2.0)
			r17 = fma(r1, 10.944444168497027, 1)
			r18 = floor(r16)
			r16 = fma(r1, 7.1666661699613137, 0)
			r19 = fma(r1, 10.944444168497027, 1)
			r1 = fma(3.4090909275634229, r8, 1.2899999618530273)
			r20 = fma(3.0454549087473204, r8, 2.9700000286102295)
			r8 = (r3 >= 0)
			r21 = (r8 and 1.0 or 0.0)
			r8 = (r3 >= 0.18000000715255737)
			r22 = (r8 and 1.0 or 0.0)
			r8 = (r5 * 0)
			r5 = A.ScaleAttr[2]
			r23 = (r15 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r21, (-1), 1)
			r25 = (r15 > 0.0)
			r15 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r22)
			r26 = fma(r21, r25, r21)
			r25 = fma(r21, 0, 0)
			r27 = fma(r21, (-1), 1)
			r21 = (r18 < 0.0)
			r28 = (r21 and 1.0 or 0.0)
			r21 = fma(r11, 1.283332916928658, 3.6400001049041748)
			r29 = (r18 > 0.0)
			r18 = (r29 and 1.0 or 0.0)
			r29 = fma(r11, (-0.49999992549419331), 2.0399999618530273)
			r30 = fma(r11, 1.283332916928658, 3.6400001049041748)
			r11 = (0.0 - r24)
			r24 = (r11 + r15)
			r15 = fma(r17, r26, r23)
			r23 = (r9 * 0)
			r9 = (r3 >= 0.40000000596046448)
			r17 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r28)
			r28 = (r9 + r18)
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r11 = A.InitRotateAttr[3]
			r31 = (r13 * 0)
			r13 = fma(r16, r26, r25)
			r16 = (r10 * 0)
			r10 = (0.0 - r17)
			r25 = fma(r22, r10, r22)
			r22 = fma(r19, r26, r27)
			r27 = fma(r23, 2.0, 0)
			r23 = (0.0 - r3)
			r19 = fma(r17, r23, r17)
			r17 = (r24 * 0)
			r24 = fma(r16, 2.0, 0)
			r16 = fma(r1, r25, r13)
			r1 = fma(r6, r25, r15)
			r6 = (r28 * 0)
			r28 = fma(r20, r25, r22)
			r20 = A.ScaleAttr[3]
			r22 = (r27 * r17)
			r25 = fma(r31, 2.0, 0)
			r31 = fma(r29, r19, r16)
			r16 = (r24 * r6)
			r29 = fma(r7, (-14.285715745420021), 14.285715745420021)
			r7 = fma(r22, (-2.0), r27)
			r27 = fma(r21, r19, r1)
			r1 = fma(r30, r19, r28)
			r19 = (r8 * r11)
			r30 = (r17 * r9)
			r17 = (r6 * r18)
			r6 = (r25 * r8)
			r8 = fma(r16, (-2.0), r24)
			r24 = fma(r19, (-2.0), r11)
			r11 = (r4 + (-0.5))
			r4 = fma(r30, (-2.0), r9)
			r9 = (r2 + (-0.5))
			r2 = fma(r17, (-2.0), r18)
			r17 = (r12 + (-0.5))
			r12 = fma(r6, (-2.0), r25)
			r6 = fma(r11, 0, r24)
			r24 = (K[5] + D[2][4])
			r11 = fma(r9, 0, r4)
			r4 = fma(r3, 4.4099998474121094, r27)
			r27 = fma(r17, 0, r2)
			r2 = fma(r3, 1.7400000095367432, r31)
			r31 = fma(r12, r29, r6)
			r12 = A.ScaleAttr[4]
			r6 = (r24 * r24)
			r17 = fma(r7, r29, r11)
			K[16] = A.LocalVecAttr[1]
			K[28] = A.LocalVecAttr[2]
			K[29] = A.LocalVecAttr[3]
			r11 = fma(r8, r29, r27)
			r27 = fma(r3, 4.4099998474121094, r1)
			r3 = (r14 * r4)
			r4 = (r6 * 0)
			r6 = cos(r31)
			K[37] = sin(r31)
			r31 = (r2 * r5)
			r5 = cos(r17)
			r2 = sin(r17)
			r17 = (r27 * r20)
			r27 = sin(r11)
			r20 = cos(r11)
			r11 = (r4 * 0.5)
			r14 = (r11 * (-1))
			r11 = (r4 * 0.5)
			r1 = (r11 * 0)
			K[10] = (r3 * D[3][2])
			K[33] = (r31 * D[3][3])
			K[8] = (r17 * D[3][4])
			r17 = (r4 * 0.5)
			r4 = (r17 * 0)
			r17 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r11 = (r2 * r20)
			r8 = (r5 * r20)
			K[34] = (r6 * r20)
			r20 = (r5 * r27)
			K[30] = (r6 * r2)
			K[31] = (r6 * r5)
			r5 = (r2 * r27)
			r2 = (r6 * r27)
			r27 = fma(r24, K[16], r4)
			r4 = (0.0 - r20)
			K[38] = fma(K[37], r11, r4)
			K[39] = fma(K[37], r8, r5)
			r4 = (0.0 - r11)
			r11 = fma(K[37], r20, r4)
			K[35] = (0.0 - r2)
			r2 = fma(r24, K[28], r14)
			r14 = fma(r24, K[29], r1)
			r24 = fma(K[37], r5, r8)
			r8 = fma(r27, r12, r17)
			r17 = fma(r2, r12, r31)
			K[11] = (0.0 - r11)
			r11 = fma(r14, r12, r3)
			r3 = (r8 * D[4][1])
			r12 = (r8 * D[6][1])
			r31 = (r8 * D[5][1])
			K[12] = (0.0 - r24)
			r24 = fma(r17, D[4][2], r3)
			r3 = fma(r17, D[5][2], r31)
			r31 = fma(r17, D[6][2], r12)
			r12 = fma(r11, D[4][3], r24)
			r24 = fma(r11, D[5][3], r3)
			r3 = fma(r11, D[6][3], r31)
			r31 = (K[5] * K[5])
			K[26] = (r12 + D[4][4])
			K[49] = (r3 + D[6][4])
			r3 = (K[5] < 0.0010000000474974513)
			r12 = (r31 * 0)
			K[32] = (r24 + D[5][4])
			r24 = (r12 * 0.5)
			r31 = (r24 * (-1))
			r24 = (r12 * 0.5)
			r11 = (r24 * 0)
			K[18] = (0.0 - K[26])
			r24 = (r12 * 0.5)
			r12 = (r24 * 0)
			r24 = fma(K[5], K[16], r12)
			r12 = fma(K[5], K[28], r31)
			K[46] = (0.0 - K[32])
			r31 = fma(K[5], K[29], r11)
			K[24] = r24
			K[21] = r12
			K[20] = r31
			if r3 then
				r3 = (K[16] * K[16])
				r31 = fma(K[28], K[28], r3)
				r3 = fma(K[29], K[29], r31)
				r31 = rsq(r3)
				r3 = (r31 * K[28])
				r12 = (r31 * K[16])
				r24 = (r31 * K[29])
				r31 = fma(r3, (-0.0010000000474974513), r2)
				r3 = fma(r12, (-0.0010000000474974513), r27)
				r12 = fma(r24, (-0.0010000000474974513), r14)
				K[24] = r3
				K[21] = r31
				K[20] = r12
			end
			K[19] = (0.0 - K[49])
			r12 = (0.0 - K[24])
			r31 = (r27 + r12)
			r12 = (0.0 - K[21])
			r27 = (r2 + r12)
			r2 = (0.0 - K[20])
			K[36] = (r14 + r2)
			r14 = (r31 * D[6][1])
			r2 = (r31 * D[5][1])
			r12 = (r31 * D[4][1])
			r31 = fma(r27, D[6][2], r14)
			r14 = fma(r27, D[5][2], r2)
			r2 = fma(r27, D[4][2], r12)
			K[41] = fma(K[36], D[6][3], r31)
			K[42] = fma(K[36], D[5][3], r14)
			r14 = fma(K[36], D[4][3], r2)
			K[27] = (0.0 + K[41])
			K[43] = (0.0 + K[42])
			K[44] = (0.0 + r14)
			r14 = (0.0 - W[17][1])
			r2 = (K[26] + r14)
			r14 = (0.0 - W[17][2])
			r31 = (K[32] + r14)
			K[9] = (0.0 - K[49])
			r14 = (r2 * r2)
			r2 = (0.0 - W[17][3])
			r12 = (K[49] + r2)
			r2 = fma(r31, r31, r14)
			K[47] = (0.0 - K[26])
			r14 = fma(r12, r12, r2)
			r12 = sqrt(r14)
			r14 = mn(r12, 3)
			K[17] = (r14 * 0.33333333333333331)
			K[48] = (0.0 - K[32])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r5 = (K[10] * r6)
			r6 = (K[8] * r7)
			r7 = (K[33] * r8)
			r8 = (0.0 - r6)
			r9 = (K[37] * r8)
			r8 = fma(K[34], r5, r9)
			r9 = (K[31] * r6)
			r10 = (K[30] * r6)
			r11 = fma(r7, K[35], r8)
			r8 = fma(r5, K[39], r9)
			r9 = fma(r5, K[38], r10)
			r10 = (0.0 + r11)
			r11 = fma(r7, K[11], r8)
			r8 = (0.0 * r6)
			r6 = (r10 * K[50])
			r12 = (0.0 + r11)
			r11 = (r10 * K[13])
			r13 = fma(r7, K[12], r9)
			r9 = fma(0.0, r5, r8)
			r5 = (r10 * K[45])
			r10 = fma(r12, K[14], r11)
			r11 = fma(r12, K[22], r6)
			r6 = (0.0 + r13)
			r13 = (0.0 - r7)
			r7 = fma(0.0, r13, r9)
			r13 = fma(r12, K[25], r5)
			r5 = fma(r6, K[23], r11)
			r11 = (r7 + 1.0)
			r7 = fma(r6, K[40], r13)
			r13 = r11
			r12 = fma(r6, K[15], r10)
			r10 = fma(K[26], r11, r5)
			r5 = fma(K[49], r11, r7)
			r7 = r5
			r6 = r10
			r9 = fma(K[32], r11, r12)
			r12 = (K[18] + r10)
			r11 = r9
			r8 = (K[46] + r9)
			r14 = (r12 * r12)
			r15 = (K[19] + r5)
			r16 = fma(r8, r8, r14)
			r14 = fma(r15, r15, r16)
			r16 = sqrt(r14)
			r17 = (r16 > 0.0)
			r18 = K[36]
			r19 = r16
			r16 = K[41]
			r20 = K[42]
			r21 = K[44]
			r22 = K[43]
			if r17 then
				r17 = (0.0 < D[2][4])
				if r17 then
					r13 = D[2][4]
				end
				if r17 then
					r23 = (1.0 / r13)
					r18 = r23
				end
				if r17 then
					r23 = (K[44] * r18)
					r19 = r23
				end
				r23 = r19
				if r17 then
					r19 = (K[43] * r18)
					r16 = r19
				end
				r19 = r16
				if r17 then
					r16 = (K[27] * r18)
					r20 = r16
				end
				r16 = K[27]
				r18 = r20
				if (not r17) then
					r17 = (K[5] + 1.0)
					r20 = (r17 * r17)
					r13 = (r20 * 0)
					r20 = (r13 * 0.5)
					r24 = (r20 * (-1))
					r20 = (r13 * 0.5)
					r25 = (r20 * 0)
					r20 = (r13 * 0.5)
					r13 = (r20 * 0)
					r20 = fma(r17, K[16], r13)
					r13 = fma(r17, K[28], r24)
					r24 = fma(r17, K[29], r25)
					r17 = (0.0 - K[24])
					r25 = (r20 + r17)
					r17 = (0.0 - K[21])
					r20 = (r13 + r17)
					r13 = (0.0 - K[20])
					r17 = (r24 + r13)
					r24 = (r25 * D[6][1])
					r13 = (r25 * D[4][1])
					r26 = (r25 * D[5][1])
					r25 = fma(r20, D[6][2], r24)
					r24 = fma(r20, D[4][2], r13)
					r13 = fma(r20, D[5][2], r26)
					r20 = fma(r17, D[6][3], r25)
					r25 = fma(r17, D[4][3], r24)
					r24 = fma(r17, D[5][3], r13)
					r17 = (0.0 + r20)
					r20 = (0.0 + r25)
					r25 = (0.0 + r24)
					r21 = r20
					r22 = r25
					r16 = r17
					r18 = r17
					r23 = r20
					r19 = r25
				end
				r25 = (r21 * r21)
				r20 = rsq(r14)
				r14 = fma(r22, r22, r25)
				r25 = fma(r16, r16, r14)
				r14 = (r12 * r20)
				r12 = sqrt(r25)
				r17 = (r8 * r20)
				r8 = (r15 * r20)
				r15 = (r12 > 0.0)
				if r15 then
					r15 = (r18 * 0)
					r18 = rsq(r25)
					r25 = (r18 * r21)
					r21 = (r18 * r22)
					r22 = (r14 * r25)
					r14 = (r18 * r16)
					r16 = fma(r17, r21, r22)
					r21 = (r23 * 0)
					r23 = fma(r8, r14, r16)
					r14 = (r19 * 0)
					r19 = fma(r23, r21, r10)
					r10 = fma(r23, r14, r9)
					r9 = fma(r23, r15, r5)
					r7 = r9
					r6 = r19
					r11 = r10
				end
			end
			r10 = (K[9] + r7)
			r7 = (K[47] + r6)
			r6 = (K[48] + r11)
			r11 = fma(K[17], r7, K[26])
			r7 = fma(K[17], r6, K[32])
			r6 = fma(K[17], r10, K[49])
			r10 = (r11 * W[11][1])
			r19 = (r11 * W[10][1])
			r9 = (r11 * W[9][1])
			r23 = (r11 * W[8][1])
			r11 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[10][2], r19)
			r19 = fma(r7, W[9][2], r9)
			r9 = fma(r7, W[8][2], r23)
			r7 = fma(r6, W[11][3], r11)
			r11 = fma(r6, W[10][3], r10)
			r10 = fma(r6, W[9][3], r19)
			r19 = fma(r6, W[8][3], r9)
			r6 = (r7 + W[11][4])
			r7 = (r11 + W[10][4])
			r11 = (r10 + W[9][4])
			r10 = (r19 + W[8][4])
			r3 = r10
			r4 = r11
			r1 = r7
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

