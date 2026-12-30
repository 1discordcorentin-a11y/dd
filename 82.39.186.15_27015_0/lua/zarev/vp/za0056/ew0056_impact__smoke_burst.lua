-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_impact__smoke_burst.lua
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
			r1 = A.ScaleAttr[1]
			r4 = (D[8][1] * D[8][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r6)
			r8 = mn(0.0, r2)
			r9 = fma(D[9][3], D[9][3], r4)
			r4 = fma(D[10][3], D[10][3], r7)
			r7 = sqrt(r9)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = sqrt(r4)
			r11 = (r5 > 0.0)
			r5 = (r8 + r1)
			r1 = (r7 > 0.0)
			r8 = r7
			if r11 then
				r7 = rsq(r6)
				r6 = r7
			else
				r6 = 0
			end
			r7 = (r10 > 0.0)
			r10 = r6
			if (not r11) then
				r10 = 0
			end
			K[40] = r10
			if (not r11) then
				r8 = 0
			end
			K[13] = r8
			if r1 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if r7 then
				r9 = rsq(r4)
				r4 = r9
			else
				r4 = 0
			end
			r9 = r4
			if r11 then
				r4 = (r10 * D[8][1])
				K[13] = r4
			end
			if r11 then
				r4 = (r10 * D[9][1])
				K[23] = r4
			else
				K[23] = 0
			end
			if r11 then
				r11 = (r10 * D[10][1])
				K[40] = r11
			end
			if (not r1) then
				r8 = 0
			end
			K[25] = r8
			if (not r7) then
				r9 = 0
			end
			K[8] = r9
			if r1 then
				r11 = (r8 * D[8][2])
				K[12] = r11
			else
				K[12] = 0
			end
			if r1 then
				r11 = (r8 * D[9][2])
				K[21] = r11
			else
				K[21] = 0
			end
			if r7 then
				r11 = (r9 * D[8][3])
				K[44] = r11
			else
				K[44] = 0
			end
			if r7 then
				r11 = (r9 * D[9][3])
				K[10] = r11
			else
				K[10] = 0
			end
			if r1 then
				r1 = (r8 * D[10][2])
				K[25] = r1
			end
			if r7 then
				r7 = (r9 * D[10][3])
				K[8] = r7
			end
			r7 = (1.0 / r3)
			r3 = (K[5] * r7)
			r7 = A.RandomAttr[3]
			r9 = A.RandomAttr[2]
			r1 = (r2 + r7)
			r8 = (r2 + r9)
			r11 = (r9 + r7)
			r10 = (K[5] * (-0.10469736757103847))
			r4 = fma(r1, 0.5, (-0.5))
			r1 = fma(r8, 0.5, (-0.5))
			r8 = fma(r11, 0.5, (-0.5))
			r11 = (r2 * 2.0)
			r6 = floor(r11)
			r11 = (r6 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r13 = (r6 > 0.0)
			r6 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.18000000715255737))
			r14 = (0.0 - r12)
			r12 = (r14 + r6)
			r6 = (r9 * 2.0)
			r14 = fma(r11, 10.944444168497027, 1)
			r15 = floor(r6)
			r6 = fma(r11, 7.1666661699613137, 0)
			r16 = fma(3.4090909275634229, r13, 1.2899999618530273)
			r17 = fma(r11, 10.944444168497027, 1)
			r11 = (r7 * 2.0)
			r18 = fma(3.0454549087473204, r13, 2.9700000286102295)
			r19 = floor(r11)
			r11 = fma(3.0454549087473204, r13, 2.9700000286102295)
			r13 = (r3 >= 0)
			r20 = (r13 and 1.0 or 0.0)
			r13 = (r3 >= 0.18000000715255737)
			r21 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.40000000596046448))
			r22 = fma(r20, (-1), 1)
			r23 = fma(r20, 0, 0)
			r24 = (r15 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(r20, (-1), 1)
			r26 = (r15 > 0.0)
			r15 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r21)
			r27 = fma(r20, r26, r20)
			r20 = (r19 < 0.0)
			r26 = (r20 and 1.0 or 0.0)
			r20 = fma(r13, 1.283332916928658, 3.6400001049041748)
			r28 = (r19 > 0.0)
			r19 = (r28 and 1.0 or 0.0)
			r28 = fma(r13, (-0.49999992549419331), 2.0399999618530273)
			r29 = (0.0 - r25)
			r25 = (r29 + r15)
			r15 = fma(r14, r27, r22)
			r22 = fma(r6, r27, r23)
			r23 = fma(r17, r27, r24)
			r17 = (r1 * 0)
			r1 = (r8 * 0)
			r8 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r6 = fma(r13, 1.283332916928658, 3.6400001049041748)
			r13 = (0.0 - r26)
			r26 = (r13 + r19)
			r19 = (r3 >= 0.40000000596046448)
			r13 = (r19 and 1.0 or 0.0)
			r19 = (r4 * 0)
			r4 = (r3 >= 1)
			r3 = (r4 and 1.0 or 0.0)
			r4 = fma(r17, 2.0, 0)
			r17 = (r12 * 0)
			r12 = (r26 * 0)
			r26 = (0.0 - r13)
			r14 = fma(r21, r26, r21)
			r21 = fma(r19, 2.0, 0)
			r19 = (0.0 - r3)
			r26 = fma(r13, r19, r13)
			r13 = fma(r1, 2.0, 0)
			r1 = (r25 * 0)
			r25 = exp2(r10)
			r10 = fma(r16, r14, r22)
			r16 = fma(r11, r14, r23)
			r23 = fma(r18, r14, r15)
			r18 = (r21 * r17)
			r15 = (r7 + (-0.5))
			r7 = (r4 * r1)
			r14 = fma(r28, r26, r10)
			r10 = fma(r6, r26, r16)
			r16 = A.ScaleAttr[3]
			r6 = (r1 * r8)
			r1 = (r17 * r27)
			r17 = fma(r20, r26, r23)
			r23 = fma(r18, (-2.0), r21)
			r18 = (r12 * r24)
			r21 = fma(r6, (-2.0), r8)
			r6 = fma(r1, (-2.0), r27)
			r1 = (r2 + (-0.5))
			r2 = fma(r25, (-14.285715745420021), 14.285715745420021)
			r25 = (r13 * r12)
			r12 = fma(r18, (-2.0), r24)
			r18 = (r9 + (-0.5))
			r9 = fma(r15, 0, r6)
			r6 = A.ScaleAttr[2]
			r15 = fma(r7, (-2.0), r4)
			r4 = fma(r1, 0, r21)
			r21 = fma(r25, (-2.0), r13)
			r13 = (K[5] + D[2][4])
			r25 = fma(r18, 0, r12)
			r18 = A.ScaleAttr[4]
			r12 = fma(r23, r2, r9)
			r9 = fma(r3, 4.4099998474121094, r10)
			r10 = fma(r15, r2, r4)
			K[24] = A.LocalVecAttr[1]
			K[15] = A.LocalVecAttr[2]
			K[14] = A.LocalVecAttr[3]
			r4 = (r13 * r13)
			r15 = fma(r21, r2, r25)
			r21 = fma(r3, 4.4099998474121094, r17)
			r17 = (r9 * r16)
			r16 = fma(r3, 1.7400000095367432, r14)
			r3 = (r4 * 0)
			r4 = cos(r12)
			K[32] = (r17 * D[3][4])
			r17 = cos(r10)
			K[28] = sin(r12)
			r12 = (r5 * r21)
			r5 = sin(r10)
			r10 = sin(r15)
			r21 = (r3 * 0.5)
			r14 = (r21 * (-1))
			r21 = cos(r15)
			r15 = (r3 * 0.5)
			r9 = (r15 * 0)
			r15 = (r3 * 0.5)
			r3 = (r15 * 0)
			K[41] = (r12 * D[3][2])
			r12 = (r16 * r6)
			r6 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			K[17] = (r4 * r17)
			r2 = (r17 * r10)
			K[19] = (r4 * r21)
			r25 = (r17 * r21)
			r17 = (r5 * r21)
			K[30] = (r4 * r5)
			r21 = (r5 * r10)
			K[45] = (r12 * D[3][3])
			r12 = (r4 * r10)
			r10 = (0.0 - r2)
			K[37] = fma(K[28], r17, r10)
			r10 = fma(r13, K[24], r3)
			K[34] = fma(K[28], r25, r21)
			r3 = (0.0 - r17)
			r17 = fma(K[28], r2, r3)
			r2 = fma(K[28], r21, r25)
			r25 = fma(r13, K[15], r14)
			K[42] = (0.0 - r12)
			r12 = fma(r10, r18, r6)
			r6 = fma(r13, K[14], r9)
			K[9] = (0.0 - r2)
			r2 = fma(r25, r18, r16)
			K[11] = (0.0 - r17)
			r17 = (r12 * D[4][1])
			r16 = fma(r6, r18, r15)
			r18 = (r12 * D[6][1])
			r15 = (r12 * D[5][1])
			r12 = fma(r2, D[4][2], r17)
			r17 = fma(r2, D[5][2], r15)
			r15 = fma(r16, D[4][3], r12)
			r12 = fma(r2, D[6][2], r18)
			r18 = fma(r16, D[5][3], r17)
			K[16] = (r15 + D[4][4])
			r15 = fma(r16, D[6][3], r12)
			r12 = (K[5] * K[5])
			K[26] = (r18 + D[5][4])
			r18 = (K[5] < 0.0010000000474974513)
			K[29] = (r15 + D[6][4])
			r15 = (r12 * 0)
			K[33] = (0.0 - K[16])
			r12 = (r15 * 0.5)
			r16 = (r12 * (-1))
			r12 = (r15 * 0.5)
			r17 = (r12 * 0)
			r12 = (r15 * 0.5)
			r15 = (r12 * 0)
			r12 = fma(K[5], K[24], r15)
			r15 = fma(K[5], K[15], r16)
			K[43] = (0.0 - K[26])
			r16 = fma(K[5], K[14], r17)
			K[22] = r12
			K[20] = r15
			K[18] = r16
			if r18 then
				r18 = (K[24] * K[24])
				r16 = fma(K[15], K[15], r18)
				r18 = fma(K[14], K[14], r16)
				r16 = rsq(r18)
				r18 = (r16 * K[15])
				r15 = (r16 * K[24])
				r12 = (r16 * K[14])
				r16 = fma(r18, (-0.0010000000474974513), r25)
				r18 = fma(r15, (-0.0010000000474974513), r10)
				r15 = fma(r12, (-0.0010000000474974513), r6)
				K[22] = r18
				K[20] = r16
				K[18] = r15
			end
			K[27] = (0.0 - K[29])
			r15 = (0.0 - K[22])
			r16 = (r10 + r15)
			r15 = (0.0 - K[20])
			r10 = (r25 + r15)
			r25 = (0.0 - K[18])
			K[31] = (r6 + r25)
			r6 = (r16 * D[6][1])
			r25 = (r16 * D[5][1])
			r15 = (r16 * D[4][1])
			r16 = fma(r10, D[6][2], r6)
			r6 = fma(r10, D[5][2], r25)
			r25 = fma(r10, D[4][2], r15)
			K[36] = fma(K[31], D[6][3], r16)
			r16 = fma(K[31], D[5][3], r6)
			r6 = fma(K[31], D[4][3], r25)
			K[38] = (0.0 + K[36])
			K[35] = (0.0 + r16)
			K[39] = (0.0 + r6)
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
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[32] * r7)
			r7 = (K[41] * r6)
			r6 = (0.0 - r5)
			r9 = (K[28] * r6)
			r6 = (K[30] * r5)
			r10 = fma(K[19], r7, r9)
			r9 = (K[17] * r5)
			r11 = (K[45] * r8)
			r8 = fma(r7, K[37], r6)
			r6 = fma(r7, K[34], r9)
			r9 = fma(r11, K[42], r10)
			r10 = fma(r11, K[9], r8)
			r8 = fma(r11, K[11], r6)
			r6 = (0.0 + r9)
			r9 = (0.0 * r5)
			r5 = (0.0 + r8)
			r8 = (r6 * K[13])
			r12 = fma(0.0, r7, r9)
			r7 = (r6 * K[40])
			r9 = (r6 * K[23])
			r6 = fma(r5, K[12], r8)
			r8 = (0.0 + r10)
			r10 = (0.0 - r11)
			r11 = fma(0.0, r10, r12)
			r12 = fma(r5, K[25], r7)
			r7 = fma(r5, K[21], r9)
			r9 = fma(r8, K[44], r6)
			r6 = (r11 + 1.0)
			r11 = r6
			r5 = fma(r8, K[8], r12)
			r12 = fma(r8, K[10], r7)
			r8 = fma(K[16], r6, r9)
			r9 = r8
			r7 = fma(K[26], r6, r12)
			r12 = (K[33] + r8)
			r10 = fma(K[29], r6, r5)
			r6 = f2i(r7)
			r5 = f2i(r10)
			r13 = (K[43] + r7)
			r14 = (r12 * r12)
			r15 = (K[27] + r10)
			r16 = fma(r13, r13, r14)
			r14 = fma(r15, r15, r16)
			r16 = sqrt(r14)
			r17 = (r16 > 0.0)
			r18 = K[36]
			r19 = K[31]
			r20 = K[35]
			r21 = r16
			r16 = K[39]
			if r17 then
				r17 = (0.0 < D[2][4])
				r22 = K[35]
				if r17 then
					r11 = D[2][4]
				end
				if r17 then
					r23 = (1.0 / r11)
					r18 = r23
				end
				if r17 then
					r23 = (K[39] * r18)
					r19 = r23
				end
				r23 = r19
				if r17 then
					r19 = (K[35] * r18)
					r20 = r19
				end
				r19 = r20
				if r17 then
					r20 = (K[38] * r18)
					r21 = r20
				end
				r20 = K[38]
				r18 = r21
				if (not r17) then
					r17 = (K[5] + 1.0)
					r21 = (r17 * r17)
					r11 = (r21 * 0)
					r21 = (r11 * 0.5)
					r24 = (r21 * (-1))
					r21 = (r11 * 0.5)
					r25 = (r21 * 0)
					r21 = (r11 * 0.5)
					r11 = (r21 * 0)
					r21 = fma(r17, K[24], r11)
					r11 = fma(r17, K[15], r24)
					r24 = fma(r17, K[14], r25)
					r17 = (0.0 - K[22])
					r25 = (r21 + r17)
					r17 = (0.0 - K[20])
					r21 = (r11 + r17)
					r11 = (0.0 - K[18])
					r17 = (r24 + r11)
					r24 = (r25 * D[4][1])
					r11 = (r25 * D[5][1])
					r26 = (r25 * D[6][1])
					r25 = fma(r21, D[4][2], r24)
					r24 = fma(r21, D[5][2], r11)
					r11 = fma(r21, D[6][2], r26)
					r21 = fma(r17, D[4][3], r25)
					r25 = fma(r17, D[5][3], r24)
					r24 = fma(r17, D[6][3], r11)
					r17 = (0.0 + r21)
					r21 = (0.0 + r25)
					r25 = (0.0 + r24)
					r16 = r17
					r22 = r21
					r20 = r25
					r23 = r17
					r19 = r21
					r18 = r25
				end
				r25 = (r16 * r16)
				r21 = rsq(r14)
				r14 = fma(r22, r22, r25)
				r25 = fma(r20, r20, r14)
				r14 = (r12 * r21)
				r12 = sqrt(r25)
				r17 = (r13 * r21)
				r13 = (r15 * r21)
				r15 = (r12 > 0.0)
				if r15 then
					r15 = (r23 * 0)
					r23 = rsq(r25)
					r25 = (r23 * r16)
					r16 = (r23 * r22)
					r22 = (r14 * r25)
					r14 = (r23 * r20)
					r23 = fma(r17, r16, r22)
					r17 = fma(r13, r14, r23)
					r14 = (r19 * 0)
					r19 = (r18 * 0)
					r18 = fma(r17, r15, r8)
					r8 = fma(r17, r14, r7)
					r14 = fma(r17, r19, r10)
					r9 = r18
					r6 = f2i(r8)
					r5 = f2i(r14)
				end
			end
			r14 = (r9 * W[10][1])
			r8 = (r9 * W[11][1])
			r18 = (r9 * W[9][1])
			r19 = (r9 * W[8][1])
			r9 = fma(i2f(r6), W[10][2], r14)
			r14 = fma(i2f(r6), W[11][2], r8)
			r8 = fma(i2f(r6), W[9][2], r18)
			r18 = fma(i2f(r6), W[8][2], r19)
			r6 = fma(i2f(r5), W[10][3], r9)
			r9 = fma(i2f(r5), W[11][3], r14)
			r14 = fma(i2f(r5), W[9][3], r8)
			r8 = fma(i2f(r5), W[8][3], r18)
			r5 = (r6 + W[10][4])
			r6 = (r9 + W[11][4])
			r9 = (r14 + W[9][4])
			r14 = (r8 + W[8][4])
			r2 = r14
			r3 = r9
			r1 = r5
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

