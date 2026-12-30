-- oink.industries
-- lua source: lua/zarev/vp/za0416/ew0416_bullet__smoke_mesh_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
			r4 = (D[9][1] * D[9][1])
			r2 = (D[10][1] * D[10][1])
			r5 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r6 = fma(D[9][3], D[9][3], r5)
			r5 = fma(D[10][3], D[10][3], r4)
			r4 = sqrt(r6)
			r7 = sqrt(r5)
			r8 = (r4 > 0.0)
			r4 = A.ScaleAttr[1]
			r9 = (r7 > 0.0)
			r7 = mn(0.0, r2)
			r10 = (r7 + (-0.0))
			r7 = clamp(r10, 0.0, 1.0)
			if r8 then
				r10 = rsq(r6)
				r6 = r10
			else
				r6 = 0
			end
			r10 = r6
			if r9 then
				r6 = rsq(r5)
				r5 = r6
			else
				r5 = 0
			end
			r6 = r5
			if (not r8) then
				r10 = 0
			end
			r5 = r10
			if (not r9) then
				r6 = 0
			end
			r11 = (r7 + r4)
			r7 = r6
			if r8 then
				r4 = (r10 * D[10][2])
				r12 = r4
			else
				r12 = 0
			end
			r4 = r12
			if r8 then
				r13 = (r10 * D[9][2])
				r14 = r13
			else
				r14 = 0
			end
			r13 = r14
			if r9 then
				r15 = (r6 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			if r9 then
				r15 = (r6 * D[9][3])
				r17 = r15
			else
				r17 = 0
			end
			if r8 then
				r8 = (r10 * D[8][2])
				r5 = r8
			end
			r8 = r5
			if r9 then
				r9 = (r6 * D[8][3])
				r7 = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r10 = (r2 + r9)
			r15 = (r9 + r6)
			r18 = (r2 + r6)
			r19 = fma(r10, 0.5, (-0.5))
			r10 = fma(r15, 0.5, (-0.5))
			r15 = fma(r18, 0.5, (-0.5))
			r18 = (r2 * 2.0)
			r20 = floor(r18)
			r18 = (r6 * 2.0)
			r21 = floor(r18)
			r18 = (r9 * 2.0)
			r22 = floor(r18)
			r18 = (r20 < 0.0)
			r23 = (r18 and 1.0 or 0.0)
			r18 = (r1 + D[2][4])
			r24 = (r20 > 0.0)
			r20 = (r24 and 1.0 or 0.0)
			r24 = (r3 + 0)
			r25 = (r3 + (-0.64999997615814209))
			r26 = (r21 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r23)
			r23 = (r26 + r20)
			r26 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r28 = A.LocalVecAttr[3]
			r29 = fma(r24, 1.8000001833989139, 0.99000000953674316)
			r30 = (r22 < 0.0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = fma(r24, 1.8000001833989139, 0.99000000953674316)
			r32 = (r22 > 0.0)
			r22 = (r32 and 1.0 or 0.0)
			r32 = fma(r24, 1.8000001833989139, 0.99000000953674316)
			r24 = (r21 > 0.0)
			r21 = (r24 and 1.0 or 0.0)
			r24 = fma(r25, 1.2571422537979227, 2.1600000858306885)
			r33 = fma(r25, 1.2571422537979227, 2.1600000858306885)
			r34 = fma(r25, 1.2571422537979227, 2.1600000858306885)
			r25 = (0.0 - r31)
			r31 = (r25 + r22)
			r25 = (0.0 - r27)
			r27 = (r25 + r21)
			r25 = (r18 * (-0.10469736757103847))
			r21 = exp2(r25)
			r25 = fma((-13.779668519565341), r21, 13.779668519565341)
			r21 = (0.0 - r25)
			r25 = (r18 + r21)
			r21 = (r25 * 14.285715745420021)
			r25 = (r21 * 0)
			r21 = (r25 * 0)
			r22 = (r25 * 0.05000000074505806)
			r35 = (r25 * 0)
			r25 = (r18 * (-0.10469736757103847))
			r18 = exp2(r25)
			r25 = fma(r18, (-14.285715745420021), 14.285715745420021)
			r18 = fma(r25, r26, r21)
			r21 = fma(r25, r20, r22)
			r22 = fma(r25, r28, r35)
			r25 = (r1 * (-0.10469736757103847))
			r35 = exp2(r25)
			r25 = fma((-13.779668519565341), r35, 13.779668519565341)
			r35 = (0.0 - r25)
			r25 = (r1 + r35)
			r35 = (r25 * 14.285715745420021)
			r25 = (r35 * 0)
			r35 = (r25 * 0)
			r36 = (r25 * 0.05000000074505806)
			r37 = (r25 * 0)
			r25 = (r1 * (-0.10469736757103847))
			r38 = exp2(r25)
			r25 = fma(r38, (-14.285715745420021), 14.285715745420021)
			r38 = (r1 < 0.0010000000474974513)
			r39 = fma(r25, r20, r36)
			r36 = (r3 >= 0)
			r40 = (r36 and 1.0 or 0.0)
			r36 = (r3 >= 0.64999997615814209)
			r41 = (r36 and 1.0 or 0.0)
			r36 = fma(r25, r28, r37)
			r37 = fma(r25, r26, r35)
			r35 = r37
			r37 = r39
			r39 = r36
			if r38 then
				r38 = (r26 * r26)
				r36 = fma(r20, r20, r38)
				r38 = fma(r28, r28, r36)
				r36 = rsq(r38)
				r38 = (r36 * r26)
				r26 = (r36 * r20)
				r20 = (r36 * r28)
				r36 = fma(r38, (-0.0010000000474974513), r18)
				r38 = fma(r26, (-0.0010000000474974513), r21)
				r26 = fma(r20, (-0.0010000000474974513), r22)
				r35 = r36
				r37 = r38
				r39 = r26
			end
			r26 = (r19 * 0.01745329238474369)
			r19 = (r10 * 0)
			r10 = (0.0 - r35)
			r35 = (r18 + r10)
			r10 = (r1 * (-0.074000599547213899))
			r1 = fma(r40, (-0.99000000953674316), 0.99000000953674316)
			r38 = fma(r40, (-0.99000000953674316), 0.99000000953674316)
			r36 = fma(r40, (-0.99000000953674316), 0.99000000953674316)
			r20 = (0.0 - r41)
			r28 = fma(r40, r20, r40)
			r20 = fma(r19, 2.0, 0)
			r19 = (0.0 - r37)
			r37 = (r21 + r19)
			r19 = (r35 * D[4][1])
			r40 = (0.0 - r39)
			r39 = (r22 + r40)
			r40 = (r35 * D[5][1])
			r25 = exp2(r10)
			r10 = fma(r37, D[4][2], r19)
			r19 = fma(r29, r28, r1)
			r1 = fma(r30, r28, r38)
			r38 = (r35 * D[6][1])
			r35 = fma(r32, r28, r36)
			r32 = fma(r37, D[5][2], r40)
			r40 = fma(r39, D[4][3], r10)
			r10 = A.ScaleAttr[2]
			r28 = fma(r37, D[6][2], r38)
			r37 = fma(r39, D[5][3], r32)
			r32 = (r15 * 0)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = A.InitRotateAttr[1]
			r38 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r30 = fma(r26, 2.0, 0.2617993950843811)
			r26 = (0.0 + r40)
			r40 = fma(r39, D[6][3], r28)
			r39 = (0.0 + r37)
			r37 = fma(r32, 2.0, 0)
			r32 = (0.0 - r3)
			r28 = fma(r41, r32, r41)
			r41 = (r31 * 0)
			r31 = (r26 * r26)
			r32 = (0.0 + r40)
			r40 = A.ScaleAttr[3]
			r29 = (r27 * 0)
			r27 = r26
			r26 = r32
			r42 = r39
			r43 = fma(r24, r28, r19)
			r24 = fma(r33, r28, r1)
			r1 = fma(r39, r39, r31)
			r39 = fma(r34, r28, r35)
			r34 = (r23 * 0)
			r23 = A.ScaleAttr[4]
			r28 = fma(r25, (-19.999995231629555), 19.999995231629555)
			r25 = fma(r3, 2.5999999046325684, r43)
			r43 = fma(r3, 2.5999999046325684, r24)
			r24 = fma(r32, r32, r1)
			r1 = fma(r3, 2.5999999046325684, r39)
			r39 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r35 = (r30 * r41)
			r31 = sqrt(r24)
			r24 = (r20 * r29)
			r33 = (r37 * r34)
			r19 = (r41 * r15)
			r41 = (r29 * r38)
			r29 = (r34 * r36)
			r34 = fma(r35, (-2.0), r30)
			r35 = fma(r24, (-2.0), r20)
			r24 = fma(r33, (-2.0), r37)
			r33 = fma(r19, (-2.0), r15)
			r19 = fma(r41, (-2.0), r38)
			r41 = fma(r29, (-2.0), r36)
			r36 = (r9 + (-0.5))
			r9 = (r2 + (-0.5))
			r2 = (r31 < 0.0010000000474974513)
			r31 = (r6 + (-0.5))
			r6 = (r11 * r25)
			r25 = (r43 * r10)
			r43 = (r1 * r40)
			r1 = fma(r36, 0, r19)
			r19 = fma(r9, 6.2831854820251465, r33)
			r9 = fma(r31, 0, r41)
			if r2 then
				r2 = (r18 * D[6][1])
				r31 = (r18 * D[5][1])
				r41 = (r18 * D[4][1])
				r33 = fma(r21, D[6][2], r2)
				r2 = fma(r21, D[5][2], r31)
				r31 = fma(r21, D[4][2], r41)
				r41 = fma(r22, D[6][3], r33)
				r33 = fma(r22, D[5][3], r2)
				r2 = fma(r22, D[4][3], r31)
				r31 = (0.0 + r41)
				r41 = (0.0 + r33)
				r33 = (0.0 + r2)
				r27 = r33
				r26 = r31
				r42 = r41
			end
			r41 = (r27 * r27)
			r31 = (r26 * r14)
			r33 = (r42 * r12)
			r2 = fma(r21, r23, r3)
			r3 = fma(r22, r23, r32)
			K[15] = (r6 * D[3][2])
			r6 = fma(r42, r42, r41)
			r41 = fma(r18, r23, r39)
			K[11] = (r25 * D[3][3])
			r25 = (r31 == r33)
			K[16] = (r43 * D[3][4])
			r43 = fma(r26, r26, r6)
			r6 = (r41 * D[6][1])
			r31 = rsq(r43)
			r43 = (r41 * D[4][1])
			r33 = fma(r34, r28, r19)
			r19 = fma(r24, r28, r9)
			r9 = fma(r2, D[6][2], r6)
			r6 = fma(r35, r28, r1)
			if r25 then
				r28 = fma(r16, 0.0010000000474974513, r12)
				r4 = r28
			end
			if r25 then
				r28 = fma(r17, 0.0010000000474974513, r14)
				r13 = r28
			end
			if r25 then
				r25 = fma(r7, 0.0010000000474974513, r5)
				r8 = r25
			end
			r25 = fma(r2, D[4][2], r43)
			r43 = (r41 * D[5][1])
			r41 = (r31 * r42)
			r42 = (r31 * r26)
			r26 = (r31 * r27)
			r31 = fma(r3, D[4][3], r25)
			r25 = sin(r19)
			r27 = (0.0 - r4)
			r5 = (r41 * r27)
			r27 = (0.0 - r8)
			r7 = (r42 * r27)
			r27 = (0.0 - r13)
			r28 = (r26 * r27)
			r27 = fma(r2, D[5][2], r43)
			r2 = fma(r3, D[6][3], r9)
			r9 = (0.0 - r13)
			r13 = (0.0 - r5)
			r5 = fma(r42, r9, r13)
			r13 = cos(r19)
			r19 = (0.0 - r4)
			r4 = (0.0 - r7)
			r7 = fma(r26, r19, r4)
			r4 = cos(r33)
			r19 = (0.0 - r8)
			r8 = (0.0 - r28)
			r28 = fma(r41, r19, r8)
			r8 = sin(r33)
			r33 = fma(r3, D[5][3], r27)
			r3 = cos(r6)
			r27 = (r5 * r5)
			r19 = sin(r6)
			K[9] = (r31 + D[4][4])
			K[8] = (r2 + D[6][4])
			K[7] = (r33 + D[5][4])
			r33 = fma(r7, r7, r27)
			r27 = (0.0 - W[17][1])
			r2 = (K[9] + r27)
			r27 = (r4 * r13)
			r31 = (0.0 - W[17][2])
			r6 = (K[7] + r31)
			r31 = fma(r28, r28, r33)
			r33 = (r8 * r3)
			r9 = rsq(r31)
			r31 = (r3 * r4)
			r43 = (r3 * r13)
			r3 = (r8 * r19)
			r14 = (r19 * r4)
			r4 = (r19 * r13)
			r19 = (r27 * r41)
			r17 = (r2 * r2)
			r2 = (r27 * r26)
			r12 = fma(r25, r31, r3)
			r16 = fma(r25, r3, r31)
			r31 = (0.0 - W[17][3])
			r3 = (K[8] + r31)
			r31 = (0.0 - r33)
			r1 = fma(r25, r14, r31)
			r31 = (r5 * r9)
			r5 = (r7 * r9)
			r7 = (r28 * r9)
			r9 = (r27 * r42)
			r27 = fma(r6, r6, r17)
			r6 = (r8 * r13)
			r8 = (0.0 - r31)
			r13 = fma(r25, r8, r2)
			r2 = (0.0 - r5)
			r8 = fma(r25, r2, r19)
			r19 = (r41 * r7)
			r2 = (0.0 - r7)
			r17 = fma(r25, r2, r9)
			r9 = fma(r3, r3, r27)
			r27 = (r12 * r42)
			r3 = sqrt(r9)
			r9 = (r1 * r42)
			r2 = (0.0 - r19)
			r19 = fma(r42, r5, r2)
			r2 = (r42 * r31)
			r42 = (0.0 - r14)
			r14 = fma(r25, r33, r42)
			r42 = (r12 * r41)
			r25 = (r1 * r41)
			r33 = (r12 * r26)
			r12 = (r26 * r5)
			r28 = (r1 * r26)
			r1 = (0.0 - r2)
			r2 = fma(r26, r7, r1)
			r1 = fma(r43, r5, r42)
			r42 = fma(r4, r5, r25)
			r5 = fma(r43, r31, r33)
			K[18] = fma(r6, r19, r13)
			r13 = fma(r43, r7, r27)
			r27 = (0.0 - r12)
			r12 = fma(r41, r31, r27)
			r41 = fma(r4, r31, r28)
			K[20] = fma(r6, r2, r8)
			K[12] = fma(r14, r19, r5)
			r5 = fma(r4, r7, r9)
			K[22] = fma(r6, r12, r17)
			K[10] = fma(r16, r19, r41)
			K[21] = fma(r14, r2, r1)
			K[13] = fma(r14, r12, r13)
			K[19] = fma(r16, r2, r42)
			r2 = mn(r3, 2)
			K[17] = fma(r16, r12, r5)
			K[14] = (r2 * 0.5)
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[15] * r8)
			r8 = (K[11] * r5)
			r5 = (K[16] * r7)
			r7 = (r8 * K[18])
			r9 = (r8 * K[20])
			r10 = fma(r6, K[12], r7)
			r7 = (r8 * K[22])
			r8 = fma(r6, K[21], r9)
			r9 = fma(r5, K[10], r10)
			r10 = fma(r6, K[13], r7)
			r7 = fma(r5, K[19], r8)
			r8 = (0.0 + r9)
			r9 = fma(r5, K[17], r10)
			r10 = (0.0 + r7)
			r7 = fma(K[14], r8, K[9])
			r8 = (0.0 + r9)
			r9 = fma(K[14], r10, K[7])
			r10 = (r7 * W[0][1])
			r5 = (r7 * W[1][1])
			r6 = fma(K[14], r8, K[8])
			r8 = (r7 * W[2][1])
			r11 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r8)
			r8 = fma(r6, W[0][3], r11)
			r11 = (r7 * W[3][1])
			r12 = fma(r6, W[1][3], r10)
			r10 = fma(r6, W[2][3], r5)
			r5 = (r8 + W[0][4])
			r8 = fma(r9, W[3][2], r11)
			r11 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = (r5 * W[7][1])
			r13 = fma(r6, W[3][3], r8)
			r8 = (r5 * W[6][1])
			r5 = (r12 + 0)
			r12 = (r7 * W[11][1])
			r14 = fma(r11, W[7][2], r10)
			r10 = (r13 + W[3][4])
			r13 = fma(r11, W[6][2], r8)
			r8 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = fma(r5, W[7][3], r14)
			r14 = fma(r9, W[11][2], r12)
			r12 = fma(r5, W[6][3], r13)
			r5 = fma(r9, W[9][2], r8)
			r8 = fma(r9, W[8][2], r11)
			r11 = fma(r10, W[7][4], r7)
			r7 = fma(r6, W[11][3], r14)
			r14 = (1.0 / r11)
			r11 = fma(r10, W[6][4], r12)
			r10 = fma(r6, W[9][3], r5)
			r5 = fma(r6, W[8][3], r8)
			r6 = (r7 + W[11][4])
			r7 = (r10 + W[9][4])
			r4 = r6
			r10 = (r11 * r14)
			r2 = r7
			r7 = (r5 + W[8][4])
			r3 = r7
			r7 = (r10 * r6)
			r1 = r7
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

